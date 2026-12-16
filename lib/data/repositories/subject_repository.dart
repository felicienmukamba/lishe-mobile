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

  /// Entité portant déjà ce code. Le serveur reconnaît les entités à leur code :
  /// deux personnes de même code y seraient confondues.
  Future<SubjectModel?> findByCode(String externalCode) async {
    final row =
        await (_db.select(_db.localSubjects)
              ..where((t) => t.externalCode.equals(externalCode.trim()))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  /// Sans code papier, l'appareil en attribue un, unique entre téléphones.
  Future<SubjectModel> create({
    required String displayLabel,
    required String subjectType,
    String? externalCode,
    int? zoneId,
  }) async {
    final uuid = const Uuid().v4();
    final code =
        asText(externalCode) ??
        'TEL-${uuid.replaceAll('-', '').substring(0, 12).toUpperCase()}';
    final row = await _db
        .into(_db.localSubjects)
        .insertReturning(
          LocalSubjectsCompanion.insert(
            localUuid: uuid,
            externalCode: code,
            displayLabel: displayLabel.trim(),
            subjectType: subjectType,
            interventionZoneId: Value(zoneId),
            isSynced: false,
            searchText: searchTextFor(code, displayLabel),
          ),
        );
    return _toModel(row);
  }

  /// Corrige une entité créée ici et pas encore connue du serveur.
  Future<void> update(
    String localUuid, {
    required String displayLabel,
    required String subjectType,
    required String externalCode,
  }) =>
      (_db.update(_db.localSubjects)..where(
            (t) => t.localUuid.equals(localUuid) & t.isSynced.equals(false),
          ))
          .write(
            LocalSubjectsCompanion(
              displayLabel: Value(displayLabel.trim()),
              subjectType: Value(subjectType),
              externalCode: Value(externalCode.trim()),
              searchText: Value(searchTextFor(externalCode, displayLabel)),
            ),
          );

  static String searchTextFor(String externalCode, String displayLabel) =>
      normalizeForSearch('$externalCode $displayLabel');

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
    localUuid: row.localUuid,
    externalCode: row.externalCode,
    displayLabel: row.displayLabel,
    subjectType: row.subjectType,
    zoneId: row.interventionZoneId,
    history: [
      for (final item in asMapList(row.historyJson))
        if ((asText(item['client_uuid']), asDateTime(item['collected_at']))
            case (final uuid?, final date?))
          (
            clientUuid: uuid,
            collectedAt: date,
            items: [
              for (final line in asMapList(item['items']))
                if ((asText(line['label']), asText(line['value'])) case (
                  final label?,
                  final value?,
                ))
                  (label, value),
            ],
          ),
    ],
    isSynced: row.isSynced,
  );
}
