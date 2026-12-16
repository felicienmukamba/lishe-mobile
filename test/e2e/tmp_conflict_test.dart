import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app_services.dart';
import 'package:mobile/core/services/attachment_store.dart';
import 'package:mobile/core/services/secure_store.dart';
import 'package:mobile/data/local/app_database.dart';
import 'package:mobile/data/remote/lishe_api.dart';
import 'package:mobile/domain/models/subject_model.dart';

import '../support/test_env.dart' show FakeDevice;

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  for (final (index, decision) in ['approve', 'reassign'].indexed) {
    test('conflit réel : $decision', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final s = AppServices(
        db: AppDatabase(NativeDatabase.memory()),
        api: LisheApi(
          baseUrl: 'http://127.0.0.1:8497/api/v1',
          readToken: const SecureStore().readToken,
        ),
        secureStore: const SecureStore(),
        attachments: AttachmentStore(Directory.systemTemp.createTempSync()),
        device: FakeDevice(),
      );
      await s.auth.login('enqueteur1@demo.test', 'password');
      await s.sync.pull();
      final victim = (await s.subjects.search(''))
          .where((v) => v.history.isNotEmpty)
          .elementAt(index);
      final before = (await s.responses.previousOf(victim))!;
      expect(before.items, isNotEmpty);
      await s.db.customStatement(
        "DELETE FROM local_subjects WHERE local_uuid = '${victim.localUuid}'",
      );
      await s.db.customStatement(
        'UPDATE local_auth_session SET last_pull_cursor = NULL',
      );
      final mine = await s.subjects.create(
        displayLabel: 'Zawadi Mbuyi',
        subjectType: 'child',
        externalCode: victim.externalCode,
        zoneId: victim.zoneId,
      );
      final survey = (await s.surveys.watchOpenSurveys().first).first;
      final uuid = await s.responses.createDraft(
        survey: survey,
        subject: mine,
        zoneId: (await s.surveys.zones()).first.id,
      );
      await s.responses.finalize(
        uuid,
        schema: await s.surveys.loadSchema(survey.versionId),
        answers: {
          'sexe': 'f', 'age_mois': 14, 'muac_mm': 111, 'poids_kg': 8.4, //
          'taille_cm': 72.5, 'oedemes': false, 'allaitement': true, //
          'repas_jour': 3, 'groupes_aliments': ['oeufs'], //
          'source_eau': 'borne', 'insecurite': 2,
        },
      );
      await s.sync.pull();
      await s.sync.push();
      await s.sync.pull();

      Future<SubjectModel> other() async =>
          (await s.subjects.find(victim.localUuid))!;
      bool holds(SubjectModel m) => m.history.any((h) => h.clientUuid == uuid);

      // Avant la décision : le rappel de l'autre personne n'a pas bougé.
      expect(holds(await other()), false);
      final during = (await s.responses.previousOf(await other()))!;
      expect(during.collectedAt, before.collectedAt);
      expect(during.items, before.items);
      expect((await s.responses.find(uuid))!.subjectLabel, 'Zawadi Mbuyi');

      final code = '${victim.externalCode}-2';
      final r = await Process.run('php', [
        '${Platform.environment['API_DIR']}/decide.php',
        decision, uuid, code, 'Zawadi Mbuyi', //
      ]);
      expect('${r.stdout}'.trim(), endsWith('OK'));
      await s.sync.pull();

      expect(await s.subjects.find(mine.localUuid), isNull);
      final response = (await s.responses.find(uuid))!;
      if (decision == 'approve') {
        expect(response.subjectLabel, victim.displayLabel);
        expect(holds(await other()), true);
      } else {
        final moved = await s.subjects.findByCode(code);
        expect(response.subjectLabel, 'Zawadi Mbuyi');
        expect(holds(moved!), true);
        expect(holds(await other()), false);
        final after = (await s.responses.previousOf(await other()))!;
        expect(after.items, before.items);
      }
      await s.db.close();
    });
  }
}
