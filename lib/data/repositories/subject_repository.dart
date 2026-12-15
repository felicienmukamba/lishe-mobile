import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/text_normalizer.dart';
import '../../domain/models/json_utils.dart';
import '../../domain/models/subject_model.dart';
import '../local/app_database.dart';

class SubjectRepository {
  SubjectRepository(this._db);

  final AppDatabase _db;

  static const searchLimit = 50;

  /// Recherche par code ou nom, dans [zoneId] et ses sous-zones.
  Future<List<SubjectModel>> search(String query, {int? zoneId}) async {
    final t = _db.localSubjects;
    final select = _db.select(t)
      ..orderBy([(t) => OrderingTerm.asc(t.displayLabel)])
      ..limit(searchLimit);
    for (final word in normalizeForSearch(query).split(' ')) {
      if (word.isEmpty) continue;
      // instr plutôt que LIKE : « % » et « _ » restent des caractères normaux.
      select.where(
        (t) => FunctionCallExpression<int>('instr', [
          t.searchText,
          Variable<String>(word),
        ]).isBiggerThanValue(0),
      );
    }
    if (zoneId != null) {
      final zones = await _withDescendants(zoneId);
      select.where((t) => t.interventionZoneId.isIn(zones));
    }
    return [for (final row in await select.get()) _toModel(row)];
  }

  Future<SubjectModel?> find(String localUuid) async {
    final row = await (_db.select(
      _db.localSubjects,
    )..where((t) => t.localUuid.equals(localUuid))).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  Future<SubjectModel> create({
    required String displayLabel,
    required String subjectType,
    String? externalCode,
    int? zoneId,
  }) async {
    final session = await _db.select(_db.localAuthSession).getSingleOrNull();
    final row = await _db
        .into(_db.localSubjects)
        .insertReturning(
          LocalSubjectsCompanion.insert(
            localUuid: const Uuid().v4(),
            organizationId: Value(session?.organizationId),
            externalCode: Value(asText(externalCode)),
            displayLabel: displayLabel.trim(),
            subjectType: subjectType,
            interventionZoneId: Value(zoneId),
            isSynced: false,
            searchText: searchTextFor(externalCode, displayLabel),
          ),
        );
    return _toModel(row);
  }

  /// Corrige une entité créée ici et pas encore acceptée par le serveur.
  Future<void> update(
    String localUuid, {
    required String displayLabel,
    required String subjectType,
    String? externalCode,
  }) =>
      (_db.update(_db.localSubjects)..where(
            (t) => t.localUuid.equals(localUuid) & t.isSynced.equals(false),
          ))
          .write(
            LocalSubjectsCompanion(
              displayLabel: Value(displayLabel.trim()),
              subjectType: Value(subjectType),
              externalCode: Value(asText(externalCode)),
              syncErrorMessage: const Value(null),
              searchText: Value(searchTextFor(externalCode, displayLabel)),
            ),
          );

  static String searchTextFor(String? externalCode, String displayLabel) =>
      normalizeForSearch('${externalCode ?? ''} $displayLabel');

  Future<Set<int>> _withDescendants(int zoneId) async {
    final zones = await _db.select(_db.localZones).get();
    final result = {zoneId};
    var before = 0;
    while (before != result.length) {
      before = result.length;
      for (final zone in zones) {
        if (result.contains(zone.parentId)) result.add(zone.id);
      }
    }
    return result;
  }

  static SubjectModel _toModel(SubjectRow row) => SubjectModel(
    id: row.id,
    localUuid: row.localUuid,
    externalCode: row.externalCode,
    displayLabel: row.displayLabel,
    subjectType: row.subjectType,
    zoneId: row.interventionZoneId,
    metadata: asMap(row.metadataJson),
    baselineSummary: asMap(row.lastBaselineSummaryJson),
    isSynced: row.isSynced,
    syncError: row.syncErrorMessage,
  );
}
