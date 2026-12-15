import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/survey_model.dart';
import '../../domain/models/survey_schema.dart';
import '../local/app_database.dart';

class SurveyRepository {
  SurveyRepository(this._db);

  final AppDatabase _db;

  /// Statuts serveur pour lesquels de nouvelles fiches sont acceptées.
  static const openStatuses = ['active', 'published'];

  Stream<List<SurveyModel>> watchOpenSurveys() {
    final s = _db.localSurveys;
    final r = _db.localResponses;
    final collected = r.id.count(filter: r.syncStatus.equals('draft').not());
    final query =
        _db.select(s).join([
            leftOuterJoin(r, r.surveyId.equalsExp(s.id), useColumns: false),
          ])
          ..addColumns([collected])
          ..where(s.status.isIn(openStatuses))
          ..groupBy([s.id])
          ..orderBy([OrderingTerm.asc(s.title)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          _toModel(row.readTable(s), row.read(collected) ?? 0),
      ],
    );
  }

  Future<SurveyModel?> findSurvey(int id) async {
    final row = await (_db.select(
      _db.localSurveys,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toModel(row, 0);
  }

  Future<SurveySchema> loadSchema(int versionId) async {
    final row = await (_db.select(
      _db.localSurveyVersions,
    )..where((t) => t.id.equals(versionId))).getSingle();
    return SurveySchema.fromJson(
      (jsonDecode(row.schemaSnapshotJson) as Map).cast<String, dynamic>(),
    );
  }

  Future<List<ZoneModel>> zones() async {
    final rows = await (_db.select(
      _db.localZones,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
    return [
      for (final row in rows)
        ZoneModel(id: row.id, parentId: row.parentId, name: row.name),
    ];
  }

  static SurveyModel _toModel(SurveyRow row, int collected) => SurveyModel(
    id: row.id,
    versionId: row.surveyVersionId,
    versionNumber: row.versionNumber,
    title: row.title,
    description: row.description,
    domain: row.domain,
    type: SurveyType.parse(row.surveyType),
    targetSubmissions: row.targetSubmissions,
    collectedCount: collected,
  );
}
