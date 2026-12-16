import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/app_exception.dart';
import 'package:mobile/data/local/app_database.dart';
import 'package:mobile/data/sync/sync_service.dart';
import 'package:mobile/domain/models/gps_point.dart';
import 'package:mobile/domain/models/subject_model.dart';
import 'package:mobile/domain/models/survey_response_model.dart';

import '../support/fake_server.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late FakeServer server;

  setUp(() async {
    env = TestEnv();
    server = env.server;
    server.pullBody['intervention_zones'] = [
      {'id': 1, 'name': 'Goma'},
      {'id': 2, 'parent_id': 1, 'name': 'Himbi'},
      {'id': 3, 'name': 'Bukavu'},
    ];
    server.pullBody['surveys'] = [demoSurvey()];
    server.pullBody['active_survey_ids'] = [1];
    server.pullBody['subjects'] = [
      {
        'id': 5,
        'external_code': 'ENF-005',
        'display_label': 'Élodie Kahindo',
        'subject_type': 'child',
        'intervention_zone_id': 2,
        'metadata': null,
        'history': [
          {
            'client_uuid': 'b1',
            'survey_id': 1,
            'collected_at': '2026-11-01T09:00:00Z',
          },
        ],
      },
    ];
    await env.auth.login('agent@ong.test', 'secret');
  });
  tearDown(() => env.dispose());

  Future<SyncReport> pull() => env.sync.pull();

  Future<String> readyResponse({
    Map<String, Object?> answers = const {'sexe': 'F', 'poids': 8, 'pb': 120},
    SubjectModel? subject,
  }) async {
    final survey = (await env.surveys.findSurvey(1))!;
    final schema = await env.surveys.loadSchema(survey.versionId);
    final uuid = await env.responses.createDraft(
      survey: survey,
      subject: subject,
      zoneId: 1,
    );
    await env.responses.finalize(uuid, schema: schema, answers: answers);
    return uuid;
  }

  Future<SyncStatus> statusOf(String uuid) async =>
      (await env.responses.find(uuid))!.status;

  group('Pull', () {
    test('enregistre le catalogue puis demande le différentiel', () async {
      expect((await pull()).outcome, SyncOutcome.success);
      expect((await env.surveys.watchOpenSurveys().first).single.id, 1);
      expect(await env.surveys.zones(), hasLength(3));

      server.pullBody = {
        'server_time': '2026-12-16T08:00:00Z',
        'is_delta': true,
        'intervention_zones': [
          {'id': 1, 'name': 'Goma'},
          {'id': 2, 'parent_id': 1, 'name': 'Himbi'},
        ],
        'surveys': <Object>[],
        'active_survey_ids': [1],
        'subjects': <Object>[],
        'response_statuses': <Object>[],
      };
      await pull();
      final calls = server.callsTo('/sync/pull');
      expect(calls[0].queryParameters, isEmpty);
      expect(
        calls[1].queryParameters['last_synced_at'],
        '2026-12-15T08:00:00Z',
      );
      expect(await env.surveys.watchOpenSurveys().first, hasLength(1));
      expect(await env.surveys.zones(), hasLength(2));
      expect(await env.subjects.search('elodie'), hasLength(1));

      // Enquête et zone retirées à l'enquêteur : elles partent de l'appareil.
      server.pullBody = {
        ...server.pullBody,
        'active_survey_ids': <Object>[],
        'intervention_zones': <Object>[],
      };
      await pull();
      expect(await env.surveys.watchOpenSurveys().first, isEmpty);
      expect(await env.subjects.search('elodie'), isEmpty);
    });

    test('objectif et type d\'entité viennent du serveur', () async {
      await pull();
      final survey = (await env.surveys.findSurvey(1))!;
      expect(survey.targetSubmissions, 50);
      expect(survey.subjectType, 'child');
    });

    test('hors ligne : échec journalisé, données intactes', () async {
      await pull();
      server.online = false;
      final report = await pull();
      expect(report.outcome, SyncOutcome.failed);
      expect(await env.surveys.watchOpenSurveys().first, hasLength(1));
      final logs = await env.db.watchSyncLogs().first;
      expect(logs.map((l) => l.status), ['failed', 'success']);
    });

    test('un formulaire inconnu est écarté et sera redemandé', () async {
      server.pullBody['surveys'] = [
        demoSurvey(),
        demoSurvey(
          id: 2,
          versionId: 20,
          schema: {
            'sections': [
              section('A', [question(1, 'a', 'signature')]),
            ],
          },
        ),
      ];
      server.pullBody['active_survey_ids'] = [1, 2];
      final report = await pull();
      expect(report.outcome, SyncOutcome.partial);
      expect(report.message, contains('signature'));
      expect(await env.surveys.watchOpenSurveys().first, hasLength(1));
      await pull();
      expect(server.callsTo('/sync/pull').last.queryParameters, isEmpty);
    });

    test('une réponse tronquée ne vide pas l\'appareil', () async {
      await pull();
      server.pullBody = {'server_time': 'x'};
      expect((await pull()).outcome, SyncOutcome.failed);
      expect(await env.surveys.watchOpenSurveys().first, hasLength(1));
    });

    test('un brouillon garde sa version quand l\'enquête évolue', () async {
      await pull();
      final survey = (await env.surveys.findSurvey(1))!;
      final uuid = await env.responses.createDraft(survey: survey);
      server.pullBody['surveys'] = [demoSurvey(versionId: 11)];
      await pull();
      expect((await env.surveys.findSurvey(1))!.versionId, 11);
      final draft = (await env.responses.find(uuid))!;
      expect(draft.surveyVersionId, 10);
      expect(await env.surveys.loadSchema(10), isNotNull);

      await env.responses.delete(uuid);
      await pull();
      await expectLater(env.surveys.loadSchema(10), throwsStateError);
    });
  });

  group('Entités', () {
    test('recherche sans accents, par code, dans les sous-zones', () async {
      await pull();
      Future<int> count(String text, [int? zone]) async =>
          (await env.subjects.search(text, zoneId: zone)).length;
      expect(await count('elodie'), 1);
      expect(await count('kahindo ELO'), 1);
      expect(await count('enf-005', 1), 1);
      expect(await count('elodie', 3), 0);
      expect(await count('%'), 0);
    });

    test('rappel de la collecte précédente', () async {
      await pull();
      final subject = (await env.subjects.search('elodie')).single;
      // Faite ailleurs : seule sa date est connue.
      final remote = (await env.responses.previousOf(subject))!;
      expect(remote.collectedAt, DateTime.utc(2026, 11, 1, 9));
      expect(remote.items, isEmpty);

      // Faite ici, même pas encore envoyée : ses valeurs sont rappelées.
      final uuid = await readyResponse(subject: subject);
      final local = (await env.responses.previousOf(subject))!;
      expect(local.items, [
        ('Sexe de l\'enfant', 'Fille'),
        ('Poids', '8 kg'),
        ('Périmètre brachial', '120 mm'),
      ]);
      final excluded = await env.responses.previousOf(subject, excluding: uuid);
      expect(excluded!.items, isEmpty);

      await env.sync.push();
      final sent = server.responses[uuid]!['subject'] as Map;
      expect(sent['external_code'], 'ENF-005');
    });

    test('valeurs d\'une collecte faite sur un autre téléphone', () async {
      final subject = (server.pullBody['subjects'] as List).first as Map;
      subject['previous_collection'] = {
        'client_uuid': 'b1',
        'survey_id': 1,
        'collected_at': '2026-11-01T09:00:00Z',
        'items': [
          {'code': 'pb', 'label': 'Périmètre brachial', 'value': '112 mm'},
        ],
      };
      Future<PreviousCollection?> previous({String? excluding}) async {
        await pull();
        return env.responses.previousOf(
          (await env.subjects.search('elodie')).single,
          excluding: excluding,
        );
      }

      expect((await previous())!.items, [('Périmètre brachial', '112 mm')]);
      expect(await previous(excluding: 'b1'), isNull);

      // Collecte plus récente sans valeurs : celles de l'ancienne ne doivent
      // pas s'afficher sous sa date.
      (subject['history'] as List).add({
        'client_uuid': 'b2',
        'survey_id': 9,
        'collected_at': '2026-11-20T09:00:00Z',
      });
      final latest = (await previous())!;
      expect(latest.collectedAt, DateTime.utc(2026, 11, 20, 9));
      expect(latest.items, isEmpty);
    });

    test('créée hors ligne : envoyée avec sa fiche puis rattachée', () async {
      await pull();
      final subject = await env.subjects.create(
        displayLabel: 'Nouveau',
        subjectType: 'child',
      );
      expect(subject.externalCode, matches(r'^TEL-[0-9A-F]{12}$'));
      final uuid = await readyResponse(subject: subject);
      await env.sync.push();
      expect(server.responses[uuid]!['subject'], {
        'external_code': subject.externalCode,
        'display_label': 'Nouveau',
        'subject_type': 'child',
      });
      expect((await env.subjects.find(subject.localUuid))!.isSynced, true);
      expect(await env.responses.countUnsynced(), 0);

      // Le serveur la renvoie avec son identifiant : pas de doublon.
      (server.pullBody['subjects'] as List).add({
        'id': 90,
        'external_code': subject.externalCode,
        'display_label': 'Nouveau',
        'subject_type': 'child',
        'intervention_zone_id': 1,
        'history': <Object>[],
      });
      await pull();
      expect(
        (await env.subjects.search('nouveau')).single.localUuid,
        subject.localUuid,
      );
    });

    group('code déjà pris par une autre personne :', () {
      late SubjectModel baraka;
      late String uuid;

      /// Baraka est créé hors ligne avec le code d'Élodie, puis le téléphone
      /// découvre Élodie avant d'avoir envoyé la fiche.
      setUp(() async {
        final subjects = server.pullBody['subjects'];
        server.pullBody['subjects'] = <Object>[];
        await pull();
        baraka = await env.subjects.create(
          displayLabel: 'Baraka',
          subjectType: 'child',
          externalCode: 'ENF-005',
        );
        uuid = await readyResponse(subject: baraka);
        server.pullBody['subjects'] = subjects;
        final report = await pull();
        expect(report.message, contains('déjà celui de « Élodie Kahindo »'));
      });

      Future<SyncReport> pullStatus(String review, String code) {
        server.pullBody['response_statuses'] = [
          {
            'client_uuid': uuid,
            'survey_id': 1,
            'review_status': review,
            'review_comment': null,
            'subject_external_code': code,
          },
        ];
        return pull();
      }

      Future<List<String>> names() async => [
        for (final s in await env.subjects.search('')) s.displayLabel,
      ];

      test('la fiche part avec le nom saisi', () async {
        await env.sync.push();
        final sent = server.responses[uuid]!['subject'] as Map;
        expect(sent['external_code'], 'ENF-005');
        expect(sent['display_label'], 'Baraka');
        // Tant que personne n'a tranché, les deux restent distincts.
        await pullStatus('flagged', 'ENF-005');
        expect(await names(), ['Baraka', 'Élodie Kahindo']);
        expect((await env.responses.find(uuid))!.subjectLabel, 'Baraka');
      });

      test('même personne selon le serveur : les deux fusionnent', () async {
        await env.sync.push();
        await pullStatus('approved', 'ENF-005');
        expect(await names(), ['Élodie Kahindo']);
        expect(
          (await env.responses.find(uuid))!.subjectLabel,
          'Élodie Kahindo',
        );
      });

      test('rattachée à un nouveau dossier : les visites suivent', () async {
        await env.sync.push();
        final next = await readyResponse(subject: baraka);
        (server.pullBody['subjects'] as List).add({
          'id': 91,
          'external_code': 'ENF-005-2',
          'display_label': 'Baraka',
          'subject_type': 'child',
          'intervention_zone_id': 1,
          'history': <Object>[],
        });
        final report = await pullStatus('flagged', 'ENF-005-2');
        expect(report.message, contains('« Baraka » (ENF-005-2)'));
        expect(await names(), ['Baraka', 'Élodie Kahindo']);

        await env.sync.push();
        final sent = server.responses[next]!['subject'] as Map;
        expect(sent['external_code'], 'ENF-005-2');

        // Un second téléchargement ne change plus rien.
        final again = await pullStatus('flagged', 'ENF-005-2');
        expect(again.message, isNot(contains('rattachée')));
      });
    });

    test(
      'fiche saisie sur la mauvaise entité : elle seule est déplacée',
      () async {
        (server.pullBody['subjects'] as List).add({
          'id': 6,
          'external_code': 'ENF-006',
          'display_label': 'Amani',
          'subject_type': 'child',
          'intervention_zone_id': 1,
          'history': <Object>[],
        });
        await pull();
        final elodie = (await env.subjects.search('elodie')).single;
        final moved = await readyResponse(subject: elodie);
        final kept = await readyResponse(subject: elodie);
        await env.sync.push();
        server.pullBody['response_statuses'] = [
          {
            'client_uuid': moved,
            'review_status': 'rejected',
            'subject_external_code': 'ENF-006',
          },
        ];
        await pull();
        final response = (await env.responses.find(moved))!;
        expect(response.subjectLabel, 'Amani');
        expect(response.status, SyncStatus.error);
        expect(
          (await env.responses.find(kept))!.subjectLabel,
          'Élodie Kahindo',
        );
      },
    );
  });

  group('Push', () {
    setUp(pull);

    test('plusieurs lots, tout est confirmé', () async {
      for (var i = 0; i < 45; i++) {
        await readyResponse();
      }
      final report = await env.sync.push();
      expect(report.outcome, SyncOutcome.success);
      expect(server.callsTo('/sync/push'), hasLength(3));
      expect(server.responses, hasLength(45));
      expect((await env.responses.watchStats().first).synced, 45);
    });

    test('réponse perdue en route : renvoi sans doublon', () async {
      final uuid = await readyResponse();
      server.dropResponses = true;
      expect((await env.sync.push()).outcome, SyncOutcome.failed);
      expect(server.responses, hasLength(1));
      expect(await statusOf(uuid), SyncStatus.readyToSync);

      server.dropResponses = false;
      expect((await env.sync.push()).outcome, SyncOutcome.success);
      expect(server.responses, hasLength(1));
      expect(await statusOf(uuid), SyncStatus.synced);
    });

    test('erreur de validation : corrigée puis renvoyée', () async {
      final bad = await readyResponse();
      final good = await readyResponse();
      server.invalid[bad] = {
        'pb': ['Valeur incohérente.'],
      };
      final report = await env.sync.push();
      expect(report.outcome, SyncOutcome.partial);
      expect(await statusOf(good), SyncStatus.synced);
      final rejected = (await env.responses.find(bad))!;
      expect(rejected.status, SyncStatus.error);
      expect(rejected.errorMessage, 'Valeur incohérente.');

      final schema = await env.surveys.loadSchema(10);
      expect(await env.responses.loadAnswers(bad, schema), {
        'sexe': 'F',
        'poids': 8,
        'pb': 120,
      });
      server.invalid.clear();
      expect(await env.responses.beginEdit(bad), true);
      await env.responses.finalize(
        bad,
        schema: schema,
        answers: {'sexe': 'F', 'poids': 8, 'pb': 121},
      );
      await env.sync.push();
      expect(await statusOf(bad), SyncStatus.synced);
    });

    test('une fiche qui fait échouer le lot est isolée', () async {
      final uuids = [for (var i = 0; i < 8; i++) await readyResponse()];
      server.poison[uuids[3]] = 422;
      server.poison[uuids[6]] = 500;
      await env.sync.push();
      expect(server.responses, hasLength(6));
      expect(await statusOf(uuids[3]), SyncStatus.error);
      expect(await statusOf(uuids[6]), SyncStatus.readyToSync);
    });

    test('panne passagère sur une fiche : renvoyée plus tard', () async {
      final uuid = await readyResponse();
      server.temporaryFailures.add(uuid);
      expect((await env.sync.push()).outcome, SyncOutcome.failed);
      expect(await statusOf(uuid), SyncStatus.readyToSync);
      server.temporaryFailures.clear();
      await env.sync.push();
      expect(await statusOf(uuid), SyncStatus.synced);
    });

    test('quota de requêtes atteint : on patiente puis on reprend', () async {
      final uuid = await readyResponse();
      server.throttled = 1;
      expect((await env.sync.push()).outcome, SyncOutcome.success);
      expect(await statusOf(uuid), SyncStatus.synced);
    });

    test('fiche rejetée par le superviseur : corrigée et renvoyée', () async {
      final source = File('${env.documents.path}/source.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      Future<String> photo(String folder) => env.attachments.import(
        source,
        clientUuid: folder,
        questionCode: 'photo',
      );
      final uuid = await readyResponse(
        answers: {'sexe': 'F', 'photo': await photo('avant')},
      );
      await env.sync.push();
      expect(server.attachments, hasLength(1));

      server.pullBody['response_statuses'] = [
        {
          'client_uuid': uuid,
          'survey_id': 1,
          'review_status': 'rejected',
          'review_comment': 'Reprendre la mesure.',
        },
      ];
      final report = await pull();
      expect(report.message, contains('1 fiche(s) rejetée(s) à corriger.'));
      final rejected = (await env.responses.find(uuid))!;
      expect(rejected.status, SyncStatus.error);
      expect(rejected.errorMessage, contains('Reprendre la mesure.'));
      // Le serveur la possède : la supprimer ici n'aurait pas de sens.
      await expectLater(
        env.responses.delete(uuid),
        throwsA(isA<LocalException>()),
      );

      await env.responses.beginEdit(uuid);
      await env.responses.finalize(
        uuid,
        schema: await env.surveys.loadSchema(10),
        answers: {'sexe': 'M', 'photo': await photo('apres')},
      );
      // Un pull ne doit pas remettre en cause la correction en attente.
      await pull();
      expect(await statusOf(uuid), SyncStatus.readyToSync);
      await env.sync.push();
      expect(server.responses[uuid]!['is_correction'], true);
      expect(server.attachments, hasLength(2));
      final corrected = (await env.responses.find(uuid))!;
      expect(corrected.isFullySynced, true);
      expect(corrected.isCorrection, false);
    });

    test('jeton expiré : rien n\'est perdu, reconnexion demandée', () async {
      final uuid = await readyResponse();
      server.tokenValid = false;
      final report = await env.sync.push();
      expect(report.needsLogin, true);
      expect(await statusOf(uuid), SyncStatus.readyToSync);
    });

    test('coupure pendant l\'envoi : reprise au démarrage', () async {
      final uuid = await readyResponse();
      await env.db.customStatement(
        "UPDATE local_responses SET sync_status = 'syncing'",
      );
      expect(await env.responses.beginEdit(uuid), false);
      await env.sync.recoverInterrupted();
      expect(await statusOf(uuid), SyncStatus.readyToSync);
    });

    test('une fiche rouverte n\'est pas envoyée à moitié corrigée', () async {
      final uuid = await readyResponse();
      await env.responses.beginEdit(uuid);
      await env.sync.push();
      expect(server.responses, isEmpty);
      expect(await statusOf(uuid), SyncStatus.draft);
    });

    test('demandes simultanées : une seule exécution à la fois', () async {
      await readyResponse();
      await Future.wait([env.sync.push(), env.sync.push()]);
      expect(server.callsTo('/sync/push'), hasLength(1));
    });

    test('photos après la fiche, une à une, avec reprise', () async {
      final source = File('${env.documents.path}/source.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      Future<String> withPhoto() async {
        final path = await env.attachments.import(
          source,
          clientUuid: 'x',
          questionCode: 'photo',
        );
        return readyResponse(answers: {'sexe': 'F', 'photo': path});
      }

      final uuid = await withPhoto();
      server.failingAttachments.add('8');
      final report = await env.sync.push();
      expect(report.outcome, SyncOutcome.partial);
      var response = (await env.responses.find(uuid))!;
      expect(response.status, SyncStatus.synced);
      expect(response.pendingAttachments, 1);
      expect(await env.responses.countUnsynced(), 1);

      server.failingAttachments.clear();
      await env.sync.push();
      response = (await env.responses.find(uuid))!;
      expect(response.isFullySynced, true);
      expect(server.attachments, ['$uuid/8']);
      expect(server.responses, hasLength(1));
    });

    test('les types de réponse survivent à l\'aller-retour', () async {
      const answers = <String, Object?>{
        'sexe': 'M',
        'naissance': '2025-01-31',
        'malade': false,
        'symptomes': ['fievre', 'toux'],
        'poids': 8.25,
        'pb': 120,
        'pb_cm': 12,
        'satisfaction': 4,
        'heure': '14:05',
      };
      final uuid = await readyResponse(
        answers: {
          ...answers,
          'position': const GpsPoint(
            latitude: -1.67,
            longitude: 29.22,
            accuracy: 6,
          ),
        },
      );
      final schema = await env.surveys.loadSchema(10);
      final loaded = await env.responses.loadAnswers(uuid, schema);
      expect(loaded.remove('position'), isA<GpsPoint>());
      expect(loaded, answers);
      await env.sync.push();
      final response = server.responses[uuid]!;
      expect(response['gps'], {'lat': -1.67, 'lng': 29.22, 'accuracy': 6});
      expect(response['intervention_zone_id'], 1);
      expect(response['collected_at'], matches(r'[+-]\d{2}:\d{2}$'));
      final sent = {
        for (final a in response['answers'] as List)
          (a as Map)['form_question_id']: a['value'],
      };
      expect(sent[1], 'M');
      expect(sent[3], 0);
      expect(sent[4], ['fievre', 'toux']);
      expect(sent[5], 8.25);
      expect(sent[9], {'lat': -1.67, 'lng': 29.22, 'accuracy': 6});
    });
  });

  group('Session', () {
    test('même identifiant d\'appareil à chaque connexion', () async {
      await env.auth.login('agent@ong.test', 'secret');
      final ids = [
        for (final call in server.callsTo('/auth/login'))
          (call.data as Map)['device_id'],
      ];
      expect(ids, hasLength(2));
      expect(ids.toSet(), hasLength(1));
    });

    test('verrouillage et reprise hors ligne', () async {
      server.online = false;
      await env.auth.logout();
      expect((await env.auth.currentSession())!.isLocked, true);
      await expectLater(
        env.auth.login('agent@ong.test', 'mauvais'),
        throwsA(isA<AuthException>()),
      );
      await env.auth.login('Agent@ong.test ', 'secret');
      expect((await env.auth.currentSession())!.isLocked, false);
      expect(await env.secureStore.readToken(), isNotNull);
    });

    test('déconnexion en ligne : jeton révoqué, données gardées', () async {
      await pull();
      await readyResponse();
      await env.auth.logout();
      expect(server.logoutCalls, 1);
      expect(await env.secureStore.readToken(), isNull);
      expect(await env.responses.countUnsynced(), 1);
    });

    test('un autre compte n\'écrase pas des fiches non envoyées', () async {
      await pull();
      await readyResponse();
      server.userId = 8;
      await expectLater(
        env.auth.login('autre@ong.test', 'secret'),
        throwsA(isA<AuthException>()),
      );
      expect((await env.auth.currentSession())!.userId, 7);
      expect(await env.secureStore.readToken(), 'tok-7');

      await env.sync.push();
      await env.auth.login('autre@ong.test', 'secret');
      expect((await env.auth.currentSession())!.userId, 8);
      expect(await env.responses.watchAll().first, isEmpty);
    });
  });

  test('base d\'une version précédente : recréée au bon format', () async {
    final file = File('${env.documents.path}/ancienne.sqlite');
    AppDatabase open(int? version) => AppDatabase(
      NativeDatabase(
        file,
        setup: version == null
            ? null
            : (db) => db.execute('PRAGMA user_version = $version'),
      ),
    );
    final old = open(null);
    await old.writeSetting('cle', 'valeur');
    await old.customStatement('DROP TABLE local_answers');
    await old.close();
    final upgraded = open(1);
    expect(await upgraded.readSetting('cle'), isNull);
    expect(await upgraded.select(upgraded.localAnswers).get(), isEmpty);
    await upgraded.close();
  });

  test('sauvegarde automatique : la photo remplacée est supprimée', () async {
    await pull();
    final survey = (await env.surveys.findSurvey(1))!;
    final schema = await env.surveys.loadSchema(10);
    final uuid = await env.responses.createDraft(survey: survey);
    final source = File('${env.documents.path}/source.jpg')
      ..writeAsBytesSync([1]);
    Future<void> save(Object? value) => env.responses.saveAnswers(
      uuid,
      schema: schema,
      changes: {'photo': value},
      sectionIndex: 1,
    );
    final path = await env.attachments.import(
      source,
      clientUuid: uuid,
      questionCode: 'photo',
    );
    await save(path);
    expect(env.attachments.resolve(path).existsSync(), true);
    await save(null);
    expect(env.attachments.resolve(path).existsSync(), false);
    expect((await env.responses.find(uuid))!.lastSectionIndex, 1);
  });
}
