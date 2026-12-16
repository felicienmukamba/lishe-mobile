@Timeout(Duration(minutes: 5))
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app_services.dart';
import 'package:mobile/core/errors/app_exception.dart';
import 'package:mobile/core/services/attachment_store.dart';
import 'package:mobile/core/services/secure_store.dart';
import 'package:mobile/data/local/app_database.dart';
import 'package:mobile/data/remote/lishe_api.dart';
import 'package:mobile/data/sync/sync_service.dart';
import 'package:mobile/domain/models/subject_model.dart';
import 'package:mobile/domain/models/survey_model.dart';
import 'package:mobile/domain/models/survey_response_model.dart';
import 'package:mobile/domain/models/survey_schema.dart';

import '../support/test_env.dart' show FakeDevice;

/// L'application face au vrai backoffice Laravel, chargé avec son jeu de
/// démonstration (`php artisan migrate:fresh --seed` sur une base jetable).
/// Le test y enregistre des fiches. Ignoré sans l'adresse du serveur :
///
/// `LISHE_API_URL=http://127.0.0.1:8000/api/v1 flutter test test/e2e`
final _url = Platform.environment['LISHE_API_URL'];

/// Compte du jeu de démonstration (`DemoSeeder`).
const _email = 'enqueteur1@demo.test';
const _password = 'password';

/// Plus petite image acceptée par le contrôle de type du serveur.
final _jpeg = base64Decode(
  '/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAAMCAgICAgMCAgIDAwMDBAYEBAQEBAgGBgUGCQgKCgkI'
  'CQkKDA8MCgsOCwkJDRENDg8QEBEQCgwSExIQEw8QEBD/yQALCAABAAEBAREA/8wABgAQEAX/2gAI'
  'AQEAAD8A0s8g/9k=',
);

void main() {
  if (_url == null) {
    test('API réelle', () {}, skip: 'LISHE_API_URL non définie');
    return;
  }

  late AppServices services;
  late Directory documents;
  late SurveyModel baseline;
  late SurveyModel followup;
  late SurveySchema schema;
  late List<ZoneModel> zones;

  setUpAll(() async {
    HttpOverrides.global = null;
    FlutterSecureStorage.setMockInitialValues({});
    documents = Directory.systemTemp.createTempSync('lishe_e2e');
    services = AppServices(
      db: AppDatabase(NativeDatabase.memory()),
      api: LisheApi(baseUrl: _url!, readToken: const SecureStore().readToken),
      secureStore: const SecureStore(),
      attachments: AttachmentStore(documents),
      device: FakeDevice(),
    );
    await services.auth.login(_email, _password);
    final report = await services.sync.pull();
    expect(report.outcome, SyncOutcome.success, reason: report.message);
    final surveys = await services.surveys.watchOpenSurveys().first;
    baseline = surveys.firstWhere((s) => s.type == SurveyType.baseline);
    followup = surveys.firstWhere((s) => s.type == SurveyType.followup);
    schema = await services.surveys.loadSchema(baseline.versionId);
    zones = await services.surveys.zones();
  });

  tearDownAll(() async {
    await services.db.close();
    documents.deleteSync(recursive: true);
  });

  /// Finalise une fiche après la même validation que l'écran de saisie.
  Future<String> collect(
    SurveyModel survey,
    SubjectModel? subject,
    Map<String, Object?> answers,
  ) async {
    final schema = await services.surveys.loadSchema(survey.versionId);
    final uuid = await services.responses.createDraft(
      survey: survey,
      subject: subject,
      zoneId: zones.first.id,
    );
    final evaluation = services.engine.evaluate(schema, answers);
    expect(
      services.engine.validate(
        schema,
        evaluation,
        referenceDate: DateTime.now(),
      ),
      isEmpty,
    );
    await services.responses.finalize(
      uuid,
      schema: schema,
      answers: evaluation.answers,
    );
    return uuid;
  }

  Map<String, Object?> child({int muac = 118, int age = 14}) => {
    'sexe': 'f',
    'age_mois': age,
    'muac_mm': muac,
    'poids_kg': 8.4,
    'taille_cm': 72.5,
    'oedemes': false,
    'allaitement': true,
    'repas_jour': 3,
    'groupes_aliments': ['cereales', 'oeufs'],
    'source_eau': 'borne',
    'insecurite': 2,
  };

  Future<SurveyResponseModel> find(String uuid) async =>
      (await services.responses.find(uuid))!;

  test('connexion refusée : message clair', () async {
    await expectLater(
      services.auth.login(_email, 'mauvais'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('incorrect'),
        ),
      ),
    );
    await expectLater(
      services.auth.login('admin@demo.test', _password),
      throwsA(isA<AuthException>()),
    );
  });

  test('catalogue : formulaires, zones et entités utilisables', () async {
    expect(zones, isNotEmpty);
    expect(baseline.targetSubmissions, greaterThan(0));
    expect(baseline.subjectType, 'child');
    expect(schema.questionsByCode['imc']!.formula, isNotNull);
    expect(schema.questionsByCode['muac_mm']!.rules.alerts, hasLength(2));
    final subjects = await services.subjects.search('');
    expect(subjects, isNotEmpty);
    // Collectes du jeu de démonstration, donc inconnues de cet appareil : leurs
    // valeurs viennent du serveur.
    final previous = [
      for (final subject in subjects)
        ?await services.responses.previousOf(subject),
    ];
    expect(previous, isNotEmpty);
    expect(
      previous.expand((p) => p.items).map((item) => item.$2),
      contains(matches(r'^\d+ mm$')),
    );

    final delta = await services.sync.pull();
    expect(delta.outcome, SyncOutcome.success, reason: delta.message);
    expect(await services.subjects.search(''), hasLength(subjects.length));
  });

  test('nouvelle entité : fiche avec photo, puis suivi', () async {
    // Nom unique : le test peut être relancé sur la même base.
    final name = 'Enfant ${DateTime.now().microsecondsSinceEpoch}';
    final subject = await services.subjects.create(
      displayLabel: name,
      subjectType: 'child',
      zoneId: zones.first.id,
    );
    final photo = File('${documents.path}/photo.jpg')..writeAsBytesSync(_jpeg);
    final first = await collect(baseline, subject, {
      ...child(),
      'photo_muac': await services.attachments.import(
        photo,
        clientUuid: 'e2e',
        questionCode: 'photo_muac',
      ),
    });
    // Le serveur range les collectes à la seconde près.
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final second = await collect(followup, subject, child(muac: 124));
    final report = await services.sync.push();
    expect(report.outcome, SyncOutcome.success, reason: report.message);
    expect((await find(first)).isFullySynced, true);
    expect((await find(second)).isFullySynced, true);

    // L'entité créée ici revient avec ses deux collectes, sans doublon.
    await services.sync.pull();
    final found = (await services.subjects.search(name)).single;
    expect(found.localUuid, subject.localUuid);
    expect(
      found.history.map((h) => h.clientUuid),
      containsAll([first, second]),
    );
  });

  test('moteurs identiques : questions masquées et champs vides', () async {
    // 3 mois : le MUAC (> 5 mois) est masqué, sa réponse est écartée.
    final uuid = await collect(baseline, null, child(age: 3));
    // 30 mois : l'allaitement (< 24 mois) est masqué.
    final other = await collect(baseline, null, {
      ...child(age: 30),
      'allaitement': null,
    });
    final report = await services.sync.push();
    expect(report.outcome, SyncOutcome.success, reason: report.message);
    expect((await find(uuid)).status, SyncStatus.synced);
    expect((await find(other)).status, SyncStatus.synced);
  });

  test('fiche incomplète : refusée avec le nom de la question', () async {
    final uuid = await services.responses.createDraft(
      survey: baseline,
      zoneId: zones.first.id,
    );
    await services.responses.finalize(
      uuid,
      schema: schema,
      answers: {...child()}..remove('poids_kg'),
    );
    await services.sync.push();
    final response = await find(uuid);
    expect(response.status, SyncStatus.error);
    expect(response.errorMessage, contains('Poids'));

    await services.responses.beginEdit(uuid);
    await services.responses.finalize(uuid, schema: schema, answers: child());
    await services.sync.push();
    expect((await find(uuid)).status, SyncStatus.synced);
  });

  test('renvoi d\'une fiche déjà reçue : aucun doublon', () async {
    final uuid = await collect(baseline, null, child());
    await services.sync.push();
    await services.db.customStatement(
      "UPDATE local_responses SET sync_status = 'ready_to_sync' "
      "WHERE client_uuid = '$uuid'",
    );
    final report = await services.sync.push();
    expect(report.outcome, SyncOutcome.success, reason: report.message);
    expect((await find(uuid)).status, SyncStatus.synced);
  });

  test('déconnexion : le jeton n\'est plus accepté', () async {
    final token = await services.secureStore.readToken();
    await services.auth.logout();
    await services.secureStore.writeToken(token);
    final report = await services.sync.pull();
    expect(report.needsLogin, true);
  });
}
