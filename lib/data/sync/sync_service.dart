import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../core/services/attachment_store.dart';
import '../../core/utils/text_normalizer.dart';
import '../../domain/models/json_utils.dart';
import '../../domain/models/survey_response_model.dart';
import '../../domain/models/survey_schema.dart';
import '../../domain/services/form_engine_service.dart';
import '../../domain/services/value_ops.dart';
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

    final notes = <String>[];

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
      await _applyZones(payload);
      await _applySurveys(payload, surveys);
      notes
        ..addAll(await _applySubjects(payload))
        ..addAll(await _followServerSubjects(payload))
        ..addAll(await _applyReviews(payload));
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
    final summary = [
      '${surveys.length} formulaire(s), ${payload.zones.length} zone(s) et '
          '${payload.subjects.length} entité(s) mis à jour.',
      ...notes,
    ].join('\n');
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
    final version = asMap(json['version']);
    final schema = asMap(version['schema']);
    _engine.checkSchema(SurveySchema.fromJson(schema));
    final settings = asMap(asMap(schema['survey'])['settings']);
    // Une affectation par zone : l'objectif de l'enquêteur est leur somme.
    final target = asMapList(json['assignments'])
        .fold(0, (sum, a) => sum + (asInt(a['target_submissions']) ?? 0));
    return LocalSurveysCompanion.insert(
      id: Value(requireInt(json['id'], 'survey.id')),
      title: asText(json['title']) ?? 'Enquête ${json['id']}',
      description: Value(asText(json['description'])),
      domain: Value(asText(json['domain'])),
      surveyType: asText(json['survey_type']) ?? 'ad_hoc',
      parentSurveyId: Value(asInt(json['parent_survey_id'])),
      surveyVersionId: requireInt(version['id'], 'version.id'),
      versionNumber: asInt(version['version_number']) ?? 1,
      schemaSnapshotJson: jsonEncode(schema),
      targetSubmissions: Value(target == 0 ? null : target),
      subjectType: Value(asText(settings['subject_type'])),
    );
  }

  Future<void> _applyZones(PullPayload payload) async {
    final zones = _db.localZones;
    await _db.delete(zones).go();
    await _db.batch(
      (b) =>
          b.insertAllOnConflictUpdate(zones, payload.zones.map(zoneFromJson)),
    );
  }

  Future<void> _applySurveys(
    PullPayload payload,
    List<LocalSurveysCompanion> surveys,
  ) async {
    final table = _db.localSurveys;
    await (_db.delete(
      table,
    )..where((t) => t.id.isNotIn(payload.activeSurveyIds))).go();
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

  /// Renvoie les remarques à montrer à l'enquêteur.
  Future<List<String>> _applySubjects(PullPayload payload) async {
    final table = _db.localSubjects;
    final local = await _db.select(table).get();
    final byId = {for (final row in local) ?row.id: row};
    // Entités créées ici : le serveur les reconnaît à leur code.
    final byCode = {
      for (final row in local)
        if (row.id == null) row.externalCode: row,
    };
    final receivedIds = <int>{};
    final rows = <LocalSubjectsCompanion>[];
    final notes = <String>[];
    for (final json in payload.subjects) {
      final id = requireInt(json['id'], 'subject.id');
      receivedIds.add(id);
      final code = asText(json['external_code']) ?? 'srv-$id';
      final label = asText(json['display_label']) ?? code;
      var known = byId[id];
      if (byCode[code] case final created? when known == null) {
        // Un libellé égal au code signifie que le serveur n'a pas de nom.
        if (label == code ||
            normalizeForSearch(created.displayLabel) ==
                normalizeForSearch(label)) {
          known = created;
        } else if (!created.isSynced) {
          // Peut-être deux personnes : on ne les confond pas ici, pour que la
          // fiche parte avec le nom saisi et que le serveur voie le conflit.
          notes.add(
            'Le code $code est déjà celui de « $label » sur le serveur. '
            '« ${created.displayLabel} » reste à part : corrigez son code s\'il '
            'est faux, sinon un superviseur vérifiera la fiche.',
          );
        }
      }
      rows.add(
        LocalSubjectsCompanion.insert(
          id: Value(id),
          localUuid: known?.localUuid ?? 'srv-$id',
          externalCode: code,
          displayLabel: label,
          subjectType: asText(json['subject_type']) ?? 'household',
          interventionZoneId: Value(asInt(json['intervention_zone_id'])),
          metadataJson: Value(jsonEncode(asMap(json['metadata']))),
          historyJson: Value(jsonEncode(_historyOf(json))),
          isSynced: true,
          searchText: SubjectRepository.searchTextFor(code, label),
        ),
      );
    }
    await _db.batch((b) => b.insertAllOnConflictUpdate(table, rows));

    final zoneIds = {for (final zone in payload.zones) ?asInt(zone['id'])};
    final removed = [
      for (final row in local)
        if (row.id case final id?
            when !receivedIds.contains(id) &&
                // Les suppressions ne sont pas dans le différentiel, mais une
                // zone retirée emporte ses entités.
                (!payload.isDelta || !zoneIds.contains(row.interventionZoneId)))
          id,
    ];
    for (final ids in _slices(removed, 500)) {
      // Une entité citée par une fiche locale reste consultable avec elle.
      final used = _db.selectOnly(_db.localResponses)
        ..addColumns([_db.localResponses.subjectLocalUuid])
        ..where(_db.localResponses.subjectLocalUuid.isNotNull());
      await (_db.delete(
        table,
      )..where((t) => t.id.isIn(ids) & t.localUuid.isNotInQuery(used))).go();
    }
    return notes;
  }

  /// Rattache les fiches envoyées à l'entité que le serveur leur a donnée : un
  /// superviseur a pu en choisir une autre quand deux personnes ont reçu le même
  /// code. Sans cela, les visites suivantes repartiraient sous l'ancien code.
  Future<List<String>> _followServerSubjects(PullPayload payload) async {
    final subjects = _db.localSubjects;
    final responses = _db.localResponses;
    final notes = <String>[];
    for (final json in payload.responseStatuses) {
      final code = asText(json['subject_external_code']);
      if (code == null) continue;
      final row =
          await (_db.select(responses).join([
                innerJoin(
                  subjects,
                  subjects.localUuid.equalsExp(responses.subjectLocalUuid),
                ),
              ])..where(responses.clientUuid.equals('${json['client_uuid']}')))
              .getSingleOrNull();
      if (row == null) continue;
      final from = row.readTable(subjects);
      final isSameCode = from.externalCode == code;
      // Conflit de code non tranché : les deux entités restent distinctes.
      final isUndecided = const {
        'flagged',
        'rejected',
      }.contains(json['review_status']);
      if (isSameCode && (from.id != null || isUndecided)) continue;
      final to =
          await (_db.select(subjects)
                ..where((t) => t.externalCode.equals(code) & t.id.isNotNull())
                ..limit(1))
              .getSingleOrNull();
      if (to == null) continue;

      final link = LocalResponsesCompanion(
        subjectLocalUuid: Value(to.localUuid),
      );
      await (_db.update(responses)
            ..where((t) => t.clientUuid.equals('${json['client_uuid']}')))
          .write(link);
      if (from.id == null) {
        // Entité provisoire : ses fiches pas encore envoyées suivent, les autres
        // ont leur propre statut.
        await (_db.update(responses)..where(
              (t) =>
                  t.subjectLocalUuid.equals(from.localUuid) &
                  t.syncStatus.equals(SyncStatus.synced.wire).not(),
            ))
            .write(link);
        final used = _db.selectOnly(responses)
          ..addColumns([responses.subjectLocalUuid])
          ..where(responses.subjectLocalUuid.isNotNull());
        await (_db.delete(subjects)..where(
              (t) =>
                  t.localUuid.equals(from.localUuid) &
                  t.localUuid.isNotInQuery(used),
            ))
            .go();
      }
      if (!isSameCode) {
        notes.add(
          'Fiche de « ${from.displayLabel} » (${from.externalCode}) rattachée '
          'par un superviseur à « ${to.displayLabel} » ($code).',
        );
      }
    }
    return notes;
  }

  /// Range les valeurs rappelées avec leur collecte : l'historique peut en
  /// contenir une plus récente, dont le serveur ne donne que la date.
  static List<Map<String, dynamic>> _historyOf(Map<String, dynamic> json) {
    final previous = asMap(json['previous_collection']);
    return [
      for (final visit in asMapList(json['history']))
        if (visit['client_uuid'] != previous['client_uuid']) visit,
      if (previous['client_uuid'] != null) previous,
    ];
  }

  /// Une fiche rejetée par un superviseur redevient modifiable ici, avec son
  /// commentaire, pour être renvoyée comme correction.
  Future<List<String>> _applyReviews(PullPayload payload) async {
    var rejected = 0;
    for (final json in payload.responseStatuses) {
      if (json['review_status'] != 'rejected') continue;
      final comment = asText(json['review_comment']);
      rejected +=
          await (_db.update(_db.localResponses)..where(
                (t) =>
                    t.clientUuid.equals('${json['client_uuid']}') &
                    t.syncStatus.equals(SyncStatus.synced.wire),
              ))
              .write(
                LocalResponsesCompanion(
                  syncStatus: Value(SyncStatus.error.wire),
                  isCorrection: const Value(true),
                  syncErrorMessage: Value(
                    comment == null
                        ? 'Rejetée par le superviseur.'
                        : 'Rejetée par le superviseur : $comment',
                  ),
                ),
              );
    }
    return [if (rejected > 0) '$rejected fiche(s) rejetée(s) à corriger.'];
  }

  // --- Push -----------------------------------------------------------------

  Future<SyncReport> _push() async {
    final tally = _PushTally();
    AppException? interruption;
    try {
      await _pushResponses(tally);
      await _pushAttachments(tally);
    } on AppException catch (e) {
      // On s'arrête là, mais ce qui a été confirmé avant reste acquis.
      interruption = e;
    } on FormatException catch (e) {
      interruption = ProtocolException(e.message);
    }

    final sent = tally.responses + tally.attachments;
    final lines = [
      if (sent > 0)
        '${tally.responses} fiche(s) et ${tally.attachments} photo(s) '
            'envoyées.',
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

    final Map<String, PushItemResult> results;
    try {
      results = await _api.push([
        for (final r in responses) await _responseToJson(r),
      ]);
    } on ServerException catch (e) {
      await _handleRejectedBatch(responses, e, tally);
      return;
    }

    await _db.transaction(() async {
      for (final response in responses) {
        await _applyResult(response, results[response.clientUuid], tally);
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

  Future<void> _applyResult(
    ResponseRow response,
    PushItemResult? result,
    _PushTally tally,
  ) async {
    final uuid = response.clientUuid;
    if (result == null || result.isTemporary) {
      final message =
          result?.message ?? 'Réception non confirmée : sera renvoyée.';
      tally.problems.add(message);
      await _setStatus(
        (t) => t.clientUuid.equals(uuid),
        SyncStatus.readyToSync,
        message: message,
      );
      return;
    }
    if (!result.isAccepted) {
      tally.rejected++;
      await _setStatus(
        (t) => t.clientUuid.equals(uuid),
        SyncStatus.error,
        message: result.message ?? 'Fiche refusée par le serveur.',
      );
      return;
    }
    tally.responses++;
    await (_db.update(
      _db.localResponses,
    )..where((t) => t.clientUuid.equals(uuid))).write(
      LocalResponsesCompanion(
        syncStatus: Value(SyncStatus.synced.wire),
        syncedAt: Value(DateTime.now().toUtc()),
        syncErrorMessage: const Value(null),
        isCorrection: const Value(false),
      ),
    );
    if (response.subjectLocalUuid case final subject?) {
      // Le serveur l'a créée avec la fiche ; son identifiant viendra au
      // prochain téléchargement.
      await (_db.update(_db.localSubjects)
            ..where((t) => t.localUuid.equals(subject)))
          .write(const LocalSubjectsCompanion(isSynced: Value(true)));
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

  Future<Map<String, Object?>> _responseToJson(ResponseRow row) async {
    final answers = await (_db.select(
      _db.localAnswers,
    )..where((t) => t.responseClientUuid.equals(row.clientUuid))).get();
    final subjectUuid = row.subjectLocalUuid;
    final subject = subjectUuid == null
        ? null
        : await (_db.select(
            _db.localSubjects,
          )..where((t) => t.localUuid.equals(subjectUuid))).getSingle();
    return {
      'client_uuid': row.clientUuid,
      'survey_id': row.surveyId,
      'survey_version_id': row.surveyVersionId,
      'intervention_zone_id': row.interventionZoneId,
      'collected_at': _withOffset(row.collectedAt),
      if (row.isCorrection) 'is_correction': true,
      if (row.gpsLat != null && row.gpsLng != null)
        'gps': {
          'lat': row.gpsLat,
          'lng': row.gpsLng,
          'accuracy': row.gpsAccuracy,
        },
      if (subject != null)
        'subject': {
          'external_code': subject.externalCode,
          'display_label': subject.displayLabel,
          'subject_type': subject.subjectType,
        },
      // Le serveur relie lui-même un suivi à l'évaluation précédente du sujet,
      // même si elle vient d'un autre appareil.
      'answers': [
        for (final a in answers)
          {'form_question_id': a.questionId, 'value': _answerValue(a)},
      ],
    };
  }

  /// Booléen en 0/1 ; photo : simple annonce, le fichier suit à part.
  static Object? _answerValue(AnswerRow row) => switch (row) {
    AnswerRow(:final valueJson?) => decodeJsonField(valueJson),
    AnswerRow(:final valueNumber?) => plainNumber(valueNumber),
    AnswerRow(:final valueText?) => valueText,
    _ => row.attachmentLocalPath?.split('/').last,
  };

  /// Avec le décalage horaire : « le jour de la collecte » n'a de sens qu'à
  /// l'heure locale.
  static String _withOffset(DateTime date) {
    final local = date.toLocal();
    final minutes = local.timeZoneOffset.inMinutes;
    String pad(int n) => '$n'.padLeft(2, '0');
    return '${local.toIso8601String().split('.').first}'
        '${minutes < 0 ? '-' : '+'}'
        '${pad(minutes.abs() ~/ 60)}:${pad(minutes.abs() % 60)}';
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
  int attachments = 0;
  int rejected = 0;
  int serverFaults = 0;

  /// Sans doublons : la même panne répétée n'est dite qu'une fois.
  final problems = <String>{};
}
