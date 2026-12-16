import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    LocalAuthSession,
    LocalZones,
    LocalSurveys,
    LocalSurveyVersions,
    LocalSubjects,
    LocalResponses,
    LocalAnswers,
    LocalSyncLogs,
    LocalSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  factory AppDatabase.open(Directory documents) => AppDatabase(
    NativeDatabase.createInBackground(
      File(p.join(documents.path, 'lishe.sqlite')),
      setup: (db) {
        // WAL + FULL : une transaction validée survit à une coupure de courant.
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = FULL');
      },
    ),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // La version 1 n'a jamais parlé qu'au serveur de test : rien à reprendre,
    // et ses formulaires ne sont pas au format de l'API réelle.
    onUpgrade: (m, from, to) async {
      for (final table in allTables.toList().reversed) {
        await m.deleteTable(table.actualTableName);
      }
      await m.createAll();
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<String?> readSetting(String key) async {
    final row = await (select(
      localSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeSetting(String key, String? value) async {
    if (value == null) {
      await (delete(localSettings)..where((t) => t.key.equals(key))).go();
    } else {
      await into(localSettings).insertOnConflictUpdate(
        LocalSettingsCompanion.insert(key: key, value: value),
      );
    }
  }

  Future<void> addSyncLog({
    required String direction,
    required String status,
    required int recordsCount,
    String? details,
  }) => into(localSyncLogs).insert(
    LocalSyncLogsCompanion.insert(
      direction: direction,
      status: status,
      recordsCount: recordsCount,
      details: Value(details),
      createdAt: DateTime.now().toUtc(),
    ),
  );

  Stream<List<SyncLogRow>> watchSyncLogs({int limit = 50}) =>
      (select(localSyncLogs)
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(limit))
          .watch();

  /// Efface tout ce qui appartient à l'utilisateur précédent de l'appareil.
  Future<void> wipeUserData() => transaction(() async {
    await delete(localAnswers).go();
    await delete(localResponses).go();
    await delete(localSubjects).go();
    await delete(localSurveyVersions).go();
    await delete(localSurveys).go();
    await delete(localZones).go();
    await delete(localSyncLogs).go();
    await delete(localAuthSession).go();
    await delete(localSettings).go();
  });
}
