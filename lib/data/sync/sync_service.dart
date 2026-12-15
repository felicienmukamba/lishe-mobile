import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../core/services/attachment_store.dart';
import '../../domain/models/json_utils.dart';
import '../../domain/models/survey_response_model.dart';
import '../../domain/models/survey_schema.dart';
import '../../domain/services/form_engine_service.dart';
import '../local/app_database.dart';
import '../local/zone_mapper.dart';
import '../remote/api_models.dart';
import '../remote/lishe_api.dart';
import '../repositories/subject_repository.dart';

enum SyncDirection { pull, push }

enum SyncOutcome { success, partial, failed }

class SyncReport {
  const SyncReport({
    required this.direction,
    required this.outcome,
    required this.recordsCount,
    required this.message,
    this.needsLogin = false,
  });

  final SyncDirection direction;
  final SyncOutcome outcome;
  final int recordsCount;
  final String message;

  /// Le jeton n'est plus valable : seule une reconnexion débloquera l'envoi.
  final bool needsLogin;
}

/// Synchronisation avec le serveur.
///
/// Garanties :
/// - une seule opération à la fois ;
/// - une fiche ne devient `synced` que sur confirmation explicite du serveur
///   pour son `client_uuid` ; sinon elle redevient `ready_to_sync` ;
/// - aucune erreur ne supprime une saisie ;
/// - chaque tentative est journalisée dans `local_sync_logs`.
class SyncService {
  SyncService(this._db, this._api, this._attachments, this._engine);

  final AppDatabase _db;
  final LisheApi _api;
  final AttachmentStore _attachments;
  final FormEngineService _engine;

  /// Opération en cours, `null` au repos.
  final activity = ValueNotifier<SyncDirection?>(null);

  /// Dernier résultat, qu'il vienne de l'utilisateur ou de l'envoi automatique.
  final lastReport = ValueNotifier<SyncReport?>(null);

  Future<void> _last = Future.value();

  Future<SyncReport> pull() => _run(SyncDirection.pull, _pull);
  Future<SyncReport> push() => _run(SyncDirection.push, _push);

  /// Une coupure pendant un envoi laisse des fiches en `syncing`. À appeler au
  /// démarrage ; le renvoi est sans risque grâce au `client_uuid`.
  Future<void> recoverInterrupted() => _setStatus(
    (t) => t.syncStatus.equals(SyncStatus.syncing.wire),
    SyncStatus.readyToSync,
  );

  Future<SyncReport> _run(
    SyncDirection direction,
    Future<SyncReport> Function() operation,
  ) {
    final result = _last.then((_) async {
      activity.value = direction;
      SyncReport report;
      try {
        report = await operation();
      } on AppException catch (e) {
        report = SyncReport(
          direction: direction,
          outcome: SyncOutcome.failed,
          recordsCount: 0,
          message: e.message,
          needsLogin: e is SessionExpiredException,
        );
      } on FormatException catch (e) {
        report = SyncReport(
          direction: direction,
          outcome: SyncOutcome.failed,
          recordsCount: 0,
          message: ProtocolException(e.message).message,
        );
      } finally {
        if (direction == SyncDirection.push) await recoverInterrupted();
        activity.value = null;
      }
      await _db.addSyncLog(
        direction: direction.name,
        status: report.outcome.name,
        recordsCount: report.recordsCount,
        details: report.message,
      );
      lastReport.value = report;
      return report;
    });
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  // --- Pull -----------------------------------------------------------------

  Future<SyncReport> _pull() async {
    final session = await _db.select(_db.localAuthSession).getSingleOrNull();
    if (session == null) throw const SessionExpiredException();
    final cursor = session.lastPullCursor;
    final payload = await _api.pull(lastSyncedAt: cursor);

    // Un formulaire que cette version de l'application ne sait pas afficher
    // est écarté et signalé, sans bloquer les autres.
    final surveys = <LocalSurveysCompanion>[];
    final rejected = <String>[];
    for (final json in payload.surveys) {
      try {
        surveys.add(_surveyFromJson(json));
      } on FormatException catch (e) {
        rejected.add('• ${json['title'] ?? json['id']} : ${e.message}');
      }
    }

    await _db.transaction(() async {
      await _applyZones(payload, isFull: cursor == null);
      await _applySurveys(payload, surveys, isFull: cursor == null);
      await _applySubjects(payload, isFull: cursor == null);
      await _db
          .update(_db.localAuthSession)
          .write(
            LocalAuthSessionCompanion(
              lastPullAt: Value(DateTime.now().toUtc()),
              // Curseur inchangé si un formulaire a été écarté : il sera
              // redemandé au prochain téléchargement.
              lastPullCursor: rejected.isEmpty
                  ? Value(payload.serverTime)
                  : const Value.absent(),
            ),
          );
    });

    final count =
        payload.zones.length + surveys.length + payload.subjects.length;
    final summary =
        '${surveys.length} formulaire(s), ${payload.zones.length} zone(s) et '
        '${payload.subjects.length} entité(s) mis à jour.';
    return SyncReport(
      direction: SyncDirection.pull,
      outcome: rejected.isEmpty ? SyncOutcome.success : SyncOutcome.partial,
      recordsCount: count,
      message: rejected.isEmpty
          ? summary
          : '$summary\nFormulaire(s) non utilisable(s) :\n'
                '${rejected.join('\n')}',
    );
  }

  LocalSurveysCompanion _surveyFromJson(Map<String, dynamic> json) {
    final schema = asMap(json['schema_snapshot_json']);
    _engine.checkSchema(SurveySchema.fromJson(schema));
    return LocalSurveysCompanion.insert(
      id: Value(requireInt(json['id'], 'survey.id')),
      organizationId: Value(asInt(json['organization_id'])),
      title: asText(json['title']) ?? 'Enquête ${json['id']}',
      description: Value(asText(json['description'])),
      domain: Value(asText(json['domain'])),
      surveyType: asText(json['survey_type']) ?? 'ad_hoc',
      parentSurveyId: Value(asInt(json['parent_survey_id'])),
      status: asText(json['status']) ?? 'active',
      surveyVersionId: requireInt(
        json['survey_version_id'],
        'survey_version_id',
      ),
      versionNumber: asInt(json['version_number']) ?? 1,
      schemaSnapshotJson: jsonEncode(schema),
      targetSubmissions: Value(asInt(json['target_submissions'])),
      updatedAt: Value(asDateTime(json['updated_at'])),
    );
  }

  Future<void> _applyZones(PullPayload payload, {required bool isFull}) async {
    final zones = _db.localZones;
    if (isFull) {
      await _db.delete(zones).go();
    } else {
      await (_db.delete(
        zones,
      )..where((t) => t.id.isIn(payload.deletedZoneIds))).go();
    }
    await _db.batch(
      (b) =>
          b.insertAllOnConflictUpdate(zones, payload.zones.map(zoneFromJson)),
    );
  }

  Future<void> _applySurveys(
    PullPayload payload,
    List<LocalSurveysCompanion> surveys, {
    required bool isFull,
  }) async {
    final table = _db.localSurveys;
    if (isFull) {
      final received = {for (final s in payload.surveys) ?asInt(s['id'])};
      await (_db.delete(table)..where((t) => t.id.isNotIn(received))).go();
    } else {
      await (_db.delete(
        table,
      )..where((t) => t.id.isIn(payload.deletedSurveyIds))).go();
    }
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(table, surveys);
      b.insertAllOnConflictUpdate(_db.localSurveyVersions, [
        for (final survey in surveys)
          LocalSurveyVersionsCompanion.insert(
            id: survey.surveyVersionId,
            surveyId: survey.id.value,
            surveyTitle: survey.title.value,
            schemaSnapshotJson: survey.schemaSnapshotJson.value,
          ),
      ]);
    });
    await _db.customUpdate(
      '''
      DELETE FROM local_survey_versions
      WHERE id NOT IN (SELECT survey_version_id FROM local_surveys)
        AND id NOT IN (SELECT survey_version_id FROM local_responses)
      ''',
      updates: {_db.localSurveyVersions},
      updateKind: UpdateKind.delete,
    );
  }

  Future<void> _applySubjects(
    PullPayload payload, {
    required bool isFull,
  }) async {
    final table = _db.localSubjects;
    final keyById = {
      for (final row in await (_db.select(
        table,
      )..where((t) => t.id.isNotNull())).get())
        row.id!: row.localUuid,
    };
    final receivedIds = <int>{};
    final rows = <LocalSubjectsCompanion>[];
    for (final json in payload.subjects) {
      final id = requireInt(json['id'], 'subject.id');
      receivedIds.add(id);
      final code = asText(json['external_code']);
      final label = asText(json['display_label']) ?? code ?? 'Entité $id';
      rows.add(
        LocalSubjectsCompanion.insert(
          id: Value(id),
          localUuid: keyById[id] ?? asText(json['local_uuid']) ?? 'srv-$id',
          organizationId: Value(asInt(json['organization_id'])),
          externalCode: Value(code),
          displayLabel: label,
          subjectType: asText(json['subject_type']) ?? 'beneficiary',
          interventionZoneId: Value(asInt(json['intervention_zone_id'])),
          metadataJson: Value(jsonEncode(asMap(json['metadata_json']))),
          lastBaselineSummaryJson: Value(
            jsonEncode(asMap(json['last_baseline_summary_json'])),
          ),
          isSynced: true,
          syncErrorMessage: const Value(null),
          searchText: SubjectRepository.searchTextFor(code, label),
        ),
      );
    }
    await _db.batch((b) => b.insertAllOnConflictUpdate(table, rows));

    final removed =
        (isFull
                ? keyById.keys.where((id) => !receivedIds.contains(id))
                : payload.deletedSubjectIds)
            .toList();
    for (final ids in _slices(removed, 500)) {
      // Une entité citée par une fiche locale reste consultable avec elle.
      final used = _db.selectOnly(_db.localResponses)
        ..addColumns([_db.localResponses.subjectLocalUuid])
        ..where(_db.localResponses.subjectLocalUuid.isNotNull());
      await (_db.delete(
        table,
      )..where((t) => t.id.isIn(ids) & t.localUuid.isNotInQuery(used))).go();
    }
  }

  // --- Push -----------------------------------------------------------------

  Future<SyncReport> _push() async {
    final tally = _PushTally();
    AppException? interruption;
    try {
      await _pushResponses(tally);
      await _pushRemainingSubjects(tally);
      await _pushAttachments(tally);
    } on AppException catch (e) {
      // On s'arrête là, mais ce qui a été confirmé avant reste acquis.
      interruption = e;
    } on FormatException catch (e) {
      interruption = ProtocolException(e.message);
    }

    final sent = tally.responses + tally.subjects + tally.attachments;
    final lines = [
      if (sent > 0)
        '${tally.responses} fiche(s), ${tally.subjects} entité(s) et '
            '${tally.attachments} photo(s) envoyées.',
      if (tally.rejected > 0) '${tally.rejected} fiche(s) à corriger.',
      ...tally.problems,
      ?interruption?.message,
    ];
    final failed =
        interruption != null || tally.rejected > 0 || tally.problems.isNotEmpty;
    return SyncReport(
      direction: SyncDirection.push,
      outcome: !failed
          ? SyncOutcome.success
          : sent > 0
          ? SyncOutcome.partial
          : SyncOutcome.failed,
      recordsCount: sent,
      message: lines.isEmpty ? 'Rien à envoyer.' : lines.join('\n'),
      needsLogin: interruption is SessionExpiredException,
    );
  }

  Future<void> _pushResponses(_PushTally tally) async {
    final ready =
        await (_db.select(_db.localResponses)
              ..where((t) => t.syncStatus.equals(SyncStatus.readyToSync.wire))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    final uuids = [for (final row in ready) row.clientUuid];
    for (final batch in _slices(uuids, AppConfig.pushBatchSize)) {
      await _pushBatch(batch, tally);
    }
  }

  Future<void> _pushBatch(List<String> uuids, _PushTally tally) async {
    final isBatch = _db.localResponses.clientUuid.isIn(uuids);
    // L'utilisateur a pu rouvrir une fiche depuis la lecture de la file : seules
    // celles qui sont encore prêtes partent, et `syncing` les verrouille.
    final responses =
        await (_db.update(_db.localResponses)..where(
              (t) => isBatch & t.syncStatus.equals(SyncStatus.readyToSync.wire),
            ))
            .writeReturning(
              LocalResponsesCompanion(
                syncStatus: Value(SyncStatus.syncing.wire),
              ),
            );
    if (responses.isEmpty) return;
    final subjects =
        await (_db.select(_db.localSubjects)..where(
              (t) =>
                  t.isSynced.equals(false) &
                  t.localUuid.isIn([
                    for (final r in responses) ?r.subjectLocalUuid,
                  ]),
            ))
            .get();

    final PushResult result;
    try {
      result = await _api.push(
        subjects: [for (final s in subjects) _subjectToJson(s)],
        responses: [for (final r in responses) await _responseToJson(r)],
      );
    } on ServerException catch (e) {
      await _handleRejectedBatch(responses, e, tally);
      return;
    }

    await _db.transaction(() async {
      await _applySubjectResults(subjects, result, tally);
      for (final response in responses) {
        await _applyResponseResult(
          response.clientUuid,
          result.responses[response.clientUuid],
          tally,
        );
      }
    });
  }

  /// Le serveur a refusé le lot entier. On le coupe en deux pour isoler la
  /// fiche fautive au lieu de bloquer toutes les autres.
  Future<void> _handleRejectedBatch(
    List<ResponseRow> responses,
    ServerException error,
    _PushTally tally,
  ) async {
    const splittable = {400, 413, 422, 500};
    if (!splittable.contains(error.statusCode)) throw error;
    final uuids = [for (final r in responses) r.clientUuid];
    if (uuids.length > 1) {
      await _setStatus((t) => t.clientUuid.isIn(uuids), SyncStatus.readyToSync);
      final middle = uuids.length ~/ 2;
      await _pushBatch(uuids.sublist(0, middle), tally);
      await _pushBatch(uuids.sublist(middle), tally);
      return;
    }
    final isServerFault = error.statusCode == 500;
    await _setStatus(
      (t) => t.clientUuid.isIn(uuids),
      isServerFault ? SyncStatus.readyToSync : SyncStatus.error,
      message: error.message,
    );
    if (isServerFault) {
      tally.problems.add('Erreur du serveur sur une fiche : ${error.message}');
    } else {
      tally.rejected++;
    }
    // Trois échecs isolés : c'est le serveur qui est en panne, pas les fiches.
    if (isServerFault && ++tally.serverFaults >= 3) throw error;
  }

  Future<void> _applyResponseResult(
    String uuid,
    PushItemResult? result,
    _PushTally tally,
  ) async {
    if (result == null) {
      tally.problems.add('Une fiche n\'a pas été confirmée par le serveur.');
      await _setStatus(
        (t) => t.clientUuid.equals(uuid),
        SyncStatus.readyToSync,
        message: 'Réception non confirmée : sera renvoyée.',
      );
      return;
    }
    if (result.isAccepted) {
      tally.responses++;
      await (_db.update(
        _db.localResponses,
      )..where((t) => t.clientUuid.equals(uuid))).write(
        LocalResponsesCompanion(
          syncStatus: Value(SyncStatus.synced.wire),
          syncedAt: Value(DateTime.now().toUtc()),
          syncErrorMessage: const Value(null),
        ),
      );
      return;
    }
    tally.rejected++;
    await _setStatus(
      (t) => t.clientUuid.equals(uuid),
      SyncStatus.error,
      message: result.message ?? 'Fiche refusée par le serveur.',
    );
  }

  Future<void> _pushRemainingSubjects(_PushTally tally) async {
    final subjects = await (_db.select(
      _db.localSubjects,
    )..where((t) => t.isSynced.equals(false))).get();
    for (final batch in _slices(subjects, AppConfig.pushBatchSize)) {
      final PushResult result;
      try {
        result = await _api.push(
          subjects: [for (final s in batch) _subjectToJson(s)],
          responses: const [],
        );
      } on ServerException catch (e) {
        // Ne doit pas empêcher l'envoi des photos qui suit.
        tally.problems.add('Entités : ${e.message}');
        continue;
      }
      await _db.transaction(() => _applySubjectResults(batch, result, tally));
    }
  }

  Future<void> _applySubjectResults(
    List<SubjectRow> subjects,
    PushResult result,
    _PushTally tally,
  ) async {
    final table = _db.localSubjects;
    for (final subject in subjects) {
      final uuid = subject.localUuid;
      final item = result.subjects[uuid];
      if (item == null) continue;
      if (!item.isAccepted || item.serverId == null) {
        final message = item.message ?? 'Entité refusée par le serveur.';
        tally.problems.add('${subject.displayLabel} : $message');
        await (_db.update(table)..where((t) => t.localUuid.equals(uuid))).write(
          LocalSubjectsCompanion(syncErrorMessage: Value(message)),
        );
        continue;
      }
      tally.subjects++;
      final id = item.serverId!;
      final known = await (_db.select(
        table,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      // Le serveur a reconnu une entité déjà téléchargée : on fusionne.
      final isDuplicate = known != null && known.localUuid != uuid;
      await (_db.update(
        _db.localResponses,
      )..where((t) => t.subjectLocalUuid.equals(uuid))).write(
        LocalResponsesCompanion(
          subjectId: Value(id),
          subjectLocalUuid: isDuplicate
              ? Value(known.localUuid)
              : const Value.absent(),
        ),
      );
      if (isDuplicate) {
        await (_db.delete(table)..where((t) => t.localUuid.equals(uuid))).go();
      } else {
        await (_db.update(table)..where((t) => t.localUuid.equals(uuid))).write(
          LocalSubjectsCompanion(
            id: Value(id),
            isSynced: const Value(true),
            syncErrorMessage: const Value(null),
          ),
        );
      }
    }
  }

  /// Les photos partent une par une, après leur fiche : une grosse image qui
  /// échoue ne remet pas en cause les données déjà reçues.
  Future<void> _pushAttachments(_PushTally tally) async {
    final answers = _db.localAnswers;
    final responses = _db.localResponses;
    final query =
        _db.select(answers).join([
          innerJoin(
            responses,
            responses.clientUuid.equalsExp(answers.responseClientUuid),
          ),
        ])..where(
          answers.attachmentLocalPath.isNotNull() &
              answers.attachmentUploaded.equals(false) &
              responses.syncStatus.equals(SyncStatus.synced.wire),
        );
    for (final row in await query.get()) {
      final answer = row.readTable(answers);
      final file = _attachments.resolve(answer.attachmentLocalPath!);
      if (!await file.exists()) {
        tally.problems.add(
          'Photo « ${answer.questionCode} » introuvable sur l\'appareil.',
        );
        continue;
      }
      try {
        await _api.uploadAttachment(
          clientUuid: answer.responseClientUuid,
          questionId: answer.questionId,
          questionCode: answer.questionCode,
          file: file,
        );
      } on ServerException catch (e) {
        tally.problems.add('Photo « ${answer.questionCode} » : ${e.message}');
        continue;
      }
      tally.attachments++;
      await (_db.update(answers)..where((t) => t.id.equals(answer.id))).write(
        const LocalAnswersCompanion(attachmentUploaded: Value(true)),
      );
    }
  }

  Map<String, Object?> _subjectToJson(SubjectRow row) => {
    'local_uuid': row.localUuid,
    'external_code': row.externalCode,
    'display_label': row.displayLabel,
    'subject_type': row.subjectType,
    'intervention_zone_id': row.interventionZoneId,
    'metadata_json': asMap(row.metadataJson),
  };

  Future<Map<String, Object?>> _responseToJson(ResponseRow row) async {
    final answers = await (_db.select(
      _db.localAnswers,
    )..where((t) => t.responseClientUuid.equals(row.clientUuid))).get();
    final subjectUuid = row.subjectLocalUuid;
    return {
      'client_uuid': row.clientUuid,
      'survey_id': row.surveyId,
      'survey_version_id': row.surveyVersionId,
      'subject_id': row.subjectId,
      // `srv-…` n'a de sens que sur cet appareil.
      'subject_local_uuid': subjectUuid?.startsWith('srv-') ?? true
          ? null
          : subjectUuid,
      'parent_response_id': row.parentResponseId,
      'intervention_zone_id': row.interventionZoneId,
      'collected_at': row.collectedAt.toUtc().toIso8601String(),
      'gps_lat': row.gpsLat,
      'gps_lng': row.gpsLng,
      'gps_accuracy': row.gpsAccuracy,
      'answers': [
        for (final a in answers)
          {
            'question_id': a.questionId,
            'question_code': a.questionCode,
            'value_text': a.valueText,
            'value_number': a.valueNumber,
            'value_json': decodeJsonField(a.valueJson),
            'has_attachment': a.attachmentLocalPath != null,
          },
      ],
    };
  }

  Future<void> _setStatus(
    Expression<bool> Function($LocalResponsesTable t) filter,
    SyncStatus status, {
    String? message,
  }) => (_db.update(_db.localResponses)..where(filter)).write(
    LocalResponsesCompanion(
      syncStatus: Value(status.wire),
      syncErrorMessage: message == null ? const Value.absent() : Value(message),
    ),
  );

  static Iterable<List<T>> _slices<T>(List<T> items, int size) sync* {
    for (var start = 0; start < items.length; start += size) {
      yield items.sublist(start, math.min(start + size, items.length));
    }
  }
}

class _PushTally {
  int responses = 0;
  int subjects = 0;
  int attachments = 0;
  int rejected = 0;
  int serverFaults = 0;

  /// Sans doublons : la même panne répétée n'est dite qu'une fois.
  final problems = <String>{};
}
