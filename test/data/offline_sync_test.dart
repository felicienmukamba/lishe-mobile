import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/app_exception.dart';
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
    server.pullBody['zones'] = [
      {'id': 1, 'name': 'Goma'},
      {'id': 2, 'parent_id': 1, 'name': 'Himbi'},
      {'id': 3, 'name': 'Bukavu'},
    ];
    server.pullBody['surveys'] = [demoSurvey()];
    server.pullBody['subjects'] = [
      {
        'id': 5,
        'external_code': 'ENF-005',
        'display_label': 'Élodie Kahindo',
        'subject_type': 'child',
        'intervention_zone_id': 2,
        'last_baseline_summary_json': {
          'response_id': 88,
          'collected_at': '2026-11-01T09:00:00Z',
          'items': [
            {'label': 'Poids', 'value': '8,4 kg'},
          ],
        },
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
        'zones': <Object>[],
        'surveys': <Object>[],
        'subjects': <Object>[],
        'deleted': {
          'zone_ids': [3],
        },
      };
      await pull();
      final calls = server.callsTo('/sync/pull');
      expect(calls[0].queryParameters, isEmpty);
      expect(
        calls[1].queryParameters['last_synced_at'],
        '2026-12-15T08:00:00.123456Z',
      );
      expect(await env.surveys.watchOpenSurveys().first, hasLength(1));
      expect(await env.surveys.zones(), hasLength(2));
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
              {
                'questions': [
                  {'id': 1, 'type': 'signature'},
                ],
              },
            ],
          },
        ),
      ];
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

    test('le suivi référence la collecte précédente', () async {
      await pull();
      final subject = (await env.subjects.search('elodie')).single;
      expect(subject.baselineItems, [('Poids', '8,4 kg')]);
      final uuid = await readyResponse(subject: subject);
      await env.sync.push();
      final sent = server.responses[uuid]!;
      expect(sent['parent_response_id'], 88);
      expect(sent['subject_id'], 5);
      expect(sent['subject_local_uuid'], isNull);
    });

    test('créée hors ligne : envoyée avec sa fiche puis rattachée', () async {
      await pull();
      final subject = await env.subjects.create(
        displayLabel: 'Nouveau',
        subjectType: 'child',
      );
      final uuid = await readyResponse(subject: subject);
      await env.sync.push();
      expect(server.responses[uuid]!['subject_local_uuid'], subject.localUuid);
      final synced = (await env.subjects.find(subject.localUuid))!;
      expect(synced.isSynced, true);
      expect(synced.id, server.subjects[subject.localUuid]);
      expect(await env.responses.countUnsynced(), 0);
    });

    test('déjà connue du serveur : fusionnée sans perdre la fiche', () async {
      await pull();
      final subject = await env.subjects.create(
        displayLabel: 'Elodie K.',
        subjectType: 'child',
      );
      server.knownSubjects[subject.localUuid] = 5;
      final uuid = await readyResponse(subject: subject);
      await env.sync.push();
      expect(await env.subjects.find(subject.localUuid), isNull);
      expect((await env.responses.find(uuid))!.subjectLabel, 'Élodie Kahindo');
    });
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
      expect(rejected.errorMessage, contains('pb : Valeur incohérente.'));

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
      server.failingAttachments.add('photo');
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
      expect(server.attachments, ['$uuid/photo']);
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
        'statut': 'Modérée',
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
      expect(server.responses[uuid]!['gps_lat'], -1.67);
      final sent = {
        for (final a in server.responses[uuid]!['answers'] as List)
          (a as Map)['question_code']: a,
      };
      expect(sent['symptomes']!['value_json'], ['fievre', 'toux']);
      expect(sent['malade']!['value_number'], 0);
    });
  });

  group('Session', () {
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
