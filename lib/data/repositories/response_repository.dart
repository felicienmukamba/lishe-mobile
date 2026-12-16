import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/attachment_store.dart';
import '../../domain/models/form_question_model.dart';
import '../../domain/models/gps_point.dart';
import '../../domain/models/json_utils.dart';
import '../../domain/models/subject_model.dart';
import '../../domain/models/survey_model.dart';
import '../../domain/models/survey_response_model.dart';
import '../../domain/models/survey_schema.dart';
import '../../domain/services/value_ops.dart';
import '../local/answer_codec.dart';
import '../local/app_database.dart';

class CollectionStats {
  const CollectionStats({
    this.drafts = 0,
    this.pending = 0,
    this.errors = 0,
    this.synced = 0,
    this.pendingAttachments = 0,
  });

  final int drafts;

  /// Fiches prêtes ou en cours d'envoi.
  final int pending;
  final int errors;
  final int synced;
  final int pendingAttachments;
}

class ResponseRepository {
  ResponseRepository(this._db, this._attachments);

  final AppDatabase _db;
  final AttachmentStore _attachments;

  static const _editable = ['draft', 'ready_to_sync', 'error'];

  Future<String> createDraft({
    required SurveyModel survey,
    SubjectModel? subject,
    int? zoneId,
  }) async {
    final now = DateTime.now().toUtc();
    final uuid = const Uuid().v4();
    await _db
        .into(_db.localResponses)
        .insert(
          LocalResponsesCompanion.insert(
            clientUuid: uuid,
            surveyId: survey.id,
            surveyVersionId: survey.versionId,
            subjectLocalUuid: Value(subject?.localUuid),
            interventionZoneId: Value(subject?.zoneId ?? zoneId),
            collectedAt: now,
            syncStatus: SyncStatus.draft.wire,
            updatedAt: now,
          ),
        );
    return uuid;
  }

  Future<SurveyResponseModel?> find(String clientUuid) async =>
      (await _query(clientUuid: clientUuid).get()).map(_toModel).firstOrNull;

  Stream<List<SurveyResponseModel>> watchAll() =>
      _query().watch().map((rows) => rows.map(_toModel).toList());

  Selectable<QueryRow> _query({String? clientUuid}) => _db.customSelect(
    '''
    SELECT r.*, v.survey_title, s.display_label,
      (SELECT COUNT(*) FROM local_answers a
        WHERE a.response_client_uuid = r.client_uuid
          AND a.attachment_local_path IS NOT NULL
          AND a.attachment_uploaded = 0) AS pending_attachments
    FROM local_responses r
    JOIN local_survey_versions v ON v.id = r.survey_version_id
    LEFT JOIN local_subjects s ON s.local_uuid = r.subject_local_uuid
    ${clientUuid == null ? '' : 'WHERE r.client_uuid = ?'}
    ORDER BY r.id DESC
    ''',
    variables: [if (clientUuid != null) Variable<String>(clientUuid)],
    readsFrom: {
      _db.localResponses,
      _db.localAnswers,
      _db.localSubjects,
      _db.localSurveyVersions,
    },
  );

  SurveyResponseModel _toModel(QueryRow row) {
    final response = _db.localResponses.map(row.data);
    return SurveyResponseModel(
      clientUuid: response.clientUuid,
      surveyId: response.surveyId,
      surveyVersionId: response.surveyVersionId,
      surveyTitle: row.read<String>('survey_title'),
      status: SyncStatus.parse(response.syncStatus),
      collectedAt: response.collectedAt,
      updatedAt: response.updatedAt,
      syncedAt: response.syncedAt,
      subjectLocalUuid: response.subjectLocalUuid,
      subjectLabel: row.readNullable<String>('display_label'),
      errorMessage: response.syncErrorMessage,
      pendingAttachments: row.read<int>('pending_attachments'),
      lastSectionIndex: response.lastSectionIndex,
      isCorrection: response.isCorrection,
    );
  }

  Stream<CollectionStats> watchStats() => watchAll().map((responses) {
    int count(Set<SyncStatus> statuses) =>
        responses.where((r) => statuses.contains(r.status)).length;
    return CollectionStats(
      drafts: count({SyncStatus.draft}),
      pending: count({SyncStatus.readyToSync, SyncStatus.syncing}),
      errors: count({SyncStatus.error}),
      synced: count({SyncStatus.synced}),
      pendingAttachments: responses
          .where((r) => r.status == SyncStatus.synced)
          .fold(0, (sum, r) => sum + r.pendingAttachments),
    );
  });

  /// Fiches et photos que le serveur n'a pas encore reçues. Une entité créée
  /// ici part avec sa fiche : elle n'est pas comptée à part.
  Future<int> countUnsynced() async {
    final row = await _db.customSelect('''
      SELECT
        (SELECT COUNT(*) FROM local_responses WHERE sync_status <> 'synced')
        + (SELECT COUNT(*) FROM local_answers a
            JOIN local_responses r ON r.client_uuid = a.response_client_uuid
            WHERE r.sync_status = 'synced' AND a.attachment_uploaded = 0
              AND a.attachment_local_path IS NOT NULL) AS total
      ''').getSingle();
    return row.read<int>('total');
  }

  /// Vrai si un envoi automatique serait utile : les brouillons et les fiches à
  /// corriger attendent l'utilisateur, pas le réseau.
  Future<bool> hasDataToPush() async {
    final row = await _db.customSelect('''
      SELECT EXISTS(
        SELECT 1 FROM local_responses WHERE sync_status = 'ready_to_sync'
      ) OR EXISTS(
        SELECT 1 FROM local_answers a
        JOIN local_responses r ON r.client_uuid = a.response_client_uuid
        WHERE r.sync_status = 'synced' AND a.attachment_uploaded = 0
          AND a.attachment_local_path IS NOT NULL
      ) AS pending
      ''').getSingle();
    return row.read<bool>('pending');
  }

  Future<Map<String, Object?>> loadAnswers(
    String clientUuid,
    SurveySchema schema,
  ) async {
    final rows = await (_db.select(
      _db.localAnswers,
    )..where((t) => t.responseClientUuid.equals(clientUuid))).get();
    return {
      for (final row in rows)
        if (schema.questionsByCode[row.questionCode] case final question?)
          question.code: AnswerCodec.decode(question, (
            text: row.valueText,
            number: row.valueNumber,
            json: row.valueJson,
            attachment: row.attachmentLocalPath,
          )),
    };
  }

  /// Repasse la fiche en brouillon, ce qui la retire de la file d'envoi pendant
  /// la correction. Renvoie `false` si elle est déjà partie.
  Future<bool> beginEdit(String clientUuid) async {
    final updated =
        await (_db.update(_db.localResponses)..where(
              (t) =>
                  t.clientUuid.equals(clientUuid) &
                  t.syncStatus.isIn(_editable),
            ))
            .write(
              LocalResponsesCompanion(syncStatus: Value(SyncStatus.draft.wire)),
            );
    return updated == 1;
  }

  /// Sauvegarde automatique : écrit uniquement les réponses modifiées.
  Future<void> saveAnswers(
    String clientUuid, {
    required SurveySchema schema,
    required Map<String, Object?> changes,
    required int sectionIndex,
  }) async {
    final replacedFiles = await _db.transaction(() async {
      await _touchDraft(
        clientUuid,
        LocalResponsesCompanion(lastSectionIndex: Value(sectionIndex)),
      );
      return [
        for (final MapEntry(:key, :value) in changes.entries)
          ?await _writeAnswer(clientUuid, schema.questionsByCode[key]!, value),
      ];
    });
    // Après la validation de la transaction : jamais de fiche sans sa photo.
    for (final path in replacedFiles) {
      await _attachments.delete(path);
    }
  }

  /// Marque la fiche prête à l'envoi. [answers] ne contient que les réponses
  /// pertinentes : celles des questions masquées sont retirées.
  Future<void> finalize(
    String clientUuid, {
    required SurveySchema schema,
    required Map<String, Object?> answers,
  }) async {
    final gps = schema.questions
        .map((q) => answers[q.code])
        .whereType<GpsPoint>()
        .firstOrNull;
    final removedFiles = await _db.transaction(() async {
      await _touchDraft(
        clientUuid,
        LocalResponsesCompanion(
          syncStatus: Value(SyncStatus.readyToSync.wire),
          syncErrorMessage: const Value(null),
          gpsLat: Value(gps?.latitude),
          gpsLng: Value(gps?.longitude),
          gpsAccuracy: Value(
            gps != null && gps.accuracy.isFinite ? gps.accuracy : null,
          ),
        ),
      );
      return [
        for (final question in schema.questions)
          ?await _writeAnswer(clientUuid, question, answers[question.code]),
      ];
    });
    for (final path in removedFiles) {
      await _attachments.delete(path);
    }
  }

  Future<void> _touchDraft(
    String clientUuid,
    LocalResponsesCompanion changes,
  ) async {
    final updated =
        await (_db.update(_db.localResponses)..where(
              (t) =>
                  t.clientUuid.equals(clientUuid) &
                  t.syncStatus.equals(SyncStatus.draft.wire),
            ))
            .write(changes.copyWith(updatedAt: Value(DateTime.now().toUtc())));
    if (updated != 1) {
      throw const LocalException('Cette fiche n\'est plus modifiable.');
    }
  }

  /// Renvoie le chemin de la photo devenue inutile, le cas échéant.
  Future<String?> _writeAnswer(
    String clientUuid,
    FormQuestionModel question,
    Object? value,
  ) async {
    final table = _db.localAnswers;
    final existing =
        await (_db.select(table)..where(
              (t) =>
                  t.responseClientUuid.equals(clientUuid) &
                  t.questionId.equals(question.id),
            ))
            .getSingleOrNull();
    final oldPath = existing?.attachmentLocalPath;
    if (!isAnswered(value)) {
      if (existing != null) {
        await (_db.delete(table)..where((t) => t.id.equals(existing.id))).go();
      }
      return oldPath;
    }
    final encoded = AnswerCodec.encode(question, value!);
    final companion = LocalAnswersCompanion.insert(
      responseClientUuid: clientUuid,
      questionId: question.id,
      questionCode: question.code,
      valueText: Value(encoded.text),
      valueNumber: Value(encoded.number),
      valueJson: Value(encoded.json),
      attachmentLocalPath: Value(encoded.attachment),
      updatedAt: DateTime.now().toUtc(),
    );
    if (existing == null) {
      await _db.into(table).insert(companion);
      return null;
    }
    final isSameFile = oldPath == encoded.attachment;
    await (_db.update(table)..where((t) => t.id.equals(existing.id))).write(
      // Photo reprise lors d'une correction : elle doit repartir.
      isSameFile
          ? companion
          : companion.copyWith(attachmentUploaded: const Value(false)),
    );
    return isSameFile ? null : oldPath;
  }

  /// Dernière collecte de [subject] avant [before], hors [excluding]. Celle
  /// d'un autre appareil n'a ses valeurs que si le serveur les a transmises.
  Future<PreviousCollection?> previousOf(
    SubjectModel subject, {
    DateTime? before,
    String? excluding,
  }) async {
    bool isEarlier(String uuid, DateTime date) =>
        uuid != excluding && (before == null || date.isBefore(before));
    final local = [
      for (final row
          in await (_db.select(_db.localResponses)..where(
                (t) =>
                    t.subjectLocalUuid.equals(subject.localUuid) &
                    t.syncStatus.equals(SyncStatus.draft.wire).not(),
              ))
              .get())
        if (isEarlier(row.clientUuid, row.collectedAt)) row,
    ]..sort((a, b) => a.collectedAt.compareTo(b.collectedAt));
    final latest = local.lastOrNull;
    SubjectVisit? remote;
    for (final visit in subject.history) {
      if (visit.clientUuid != latest?.clientUuid &&
          isEarlier(visit.clientUuid, visit.collectedAt) &&
          !(remote?.collectedAt.isAfter(visit.collectedAt) ?? false)) {
        remote = visit;
      }
    }
    if (latest == null ||
        (remote?.collectedAt.isAfter(latest.collectedAt) ?? false)) {
      return remote == null
          ? null
          : PreviousCollection(
              collectedAt: remote.collectedAt,
              items: remote.items,
            );
    }
    final version = await (_db.select(
      _db.localSurveyVersions,
    )..where((t) => t.id.equals(latest.surveyVersionId))).getSingle();
    final schema = SurveySchema.fromJson(asMap(version.schemaSnapshotJson));
    final answers = await loadAnswers(latest.clientUuid, schema);
    return PreviousCollection(
      collectedAt: latest.collectedAt,
      items: [
        for (final question in schema.questions)
          if (_summaryOf(question, answers[question.code]) case final text?)
            (question.label, text),
      ].take(_summarySize).toList(),
    );
  }

  static const _summarySize = 12;

  static String? _summaryOf(FormQuestionModel question, Object? value) =>
      switch (value) {
        _ when question.type == QuestionType.photo => null,
        _ when question.type == QuestionType.longText => null,
        final bool v => v ? 'Oui' : 'Non',
        final num v => [formatNumber(v), ?question.unit].join(' '),
        final List<String> v => v.map(question.optionLabel).join(', '),
        final String v => question.optionLabel(v),
        _ => null,
      };

  /// Supprime une fiche que le serveur n'a pas reçue.
  Future<void> delete(String clientUuid) async {
    final deleted =
        await (_db.delete(_db.localResponses)..where(
              (t) =>
                  t.clientUuid.equals(clientUuid) &
                  t.isCorrection.equals(false) &
                  t.syncStatus.isIn(_editable),
            ))
            .go();
    if (deleted == 0) {
      throw const LocalException('Cette fiche est déjà envoyée.');
    }
    await _attachments.deleteAllOf(clientUuid);
  }
}
