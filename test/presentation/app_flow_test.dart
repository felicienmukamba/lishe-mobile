import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/domain/models/survey_response_model.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;

  setUp(() {
    env = TestEnv();
    env.server.pullBody['intervention_zones'] = [
      {'id': 1, 'name': 'Goma'},
    ];
    env.server.pullBody['surveys'] = [demoSurvey()];
    env.server.pullBody['active_survey_ids'] = [1];
    env.server.pullBody['subjects'] = [
      {
        'id': 5,
        'external_code': 'ENF-005',
        'display_label': 'Élodie Kahindo',
        'subject_type': 'child',
        'intervention_zone_id': 1,
        'history': [
          {
            'client_uuid': 'b1',
            'survey_id': 1,
            'collected_at': '2026-11-01T09:00:00Z',
          },
        ],
        'previous_collection': {
          'client_uuid': 'b1',
          'survey_id': 1,
          'collected_at': '2026-11-01T09:00:00Z',
          'items': [
            {'code': 'poids', 'label': 'Poids', 'value': '8,4 kg'},
          ],
        },
      },
    ];
  });

  /// Petit téléphone, texte agrandi : tout débordement fait échouer le test.
  Future<void> openApp(WidgetTester tester, {bool loggedIn = true}) async {
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    if (loggedIn) {
      await tester.runAsync(() async {
        await env.auth.login('agent@ong.test', 'secret');
        await env.sync.pull();
      });
    }
    final session = await env.auth.currentSession();
    await tester.pumpWidget(
      LisheApp(
        key: UniqueKey(),
        services: env.services,
        initialSession: session,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.runAsync(env.dispose);
  }

  /// Laisse aussi avancer ce qui échappe à l'horloge simulée (HTTP, isolats).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pumpAndSettle();
    }
  }

  /// Fait défiler la page, vers le bas puis vers le haut, jusqu'à [finder].
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    for (final step in const [-250.0, 250.0]) {
      for (var i = 0; i < 12 && finder.evaluate().isEmpty; i++) {
        await tester.drag(
          find.byType(Scrollable).first,
          Offset(0, step),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
      }
    }
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tapOn(tester, find.text(text));

  Future<void> type(WidgetTester tester, String code, String text) async {
    final field = find.byKey(Key('input-$code'));
    await reveal(tester, field);
    await tester.enterText(field, text);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
  }

  Future<void> startFollowup(WidgetTester tester) async {
    await tapText(tester, 'Suivi nutritionnel 1');
    await tester.enterText(find.byKey(const Key('subject-search')), 'elodie');
    await tester.pumpAndSettle();
    await tapText(tester, 'Élodie Kahindo');
    expect(find.textContaining('Collecte précédente'), findsOneWidget);
    expect(find.text('8,4 kg'), findsOneWidget);
    await tapText(tester, 'Commencer la fiche');
  }

  testWidgets('parcours complet hors ligne, puis synchronisation', (
    tester,
  ) async {
    await openApp(tester);
    env.server.online = false;
    env.device.online = false;
    await reveal(tester, find.text('Enquêtes disponibles (1)'));
    await startFollowup(tester);

    // Logique conditionnelle.
    expect(find.text('Symptômes observés'), findsNothing);
    await tapText(tester, 'Oui');
    expect(find.text('Symptômes observés'), findsOneWidget);
    await tapText(tester, 'Fièvre');
    await tapText(tester, 'Suivant');

    // Contrainte, alerte et calcul en direct.
    await type(tester, 'pb', '12');
    expect(find.text('La valeur doit être entre 60 et 250'), findsOneWidget);
    await type(tester, 'pb', '112');
    expect(find.text('Malnutrition sévère'), findsOneWidget);
    expect(find.text('11,2 cm'), findsOneWidget);
    await type(tester, 'poids', '7,5');
    await tapText(tester, 'Relever la position');
    expect(find.text('Précision : 6 m'), findsOneWidget);
    await tapText(tester, 'Enregistrer cette position');
    expect(find.text('-1.679200, 29.222800'), findsOneWidget);
    await tapText(tester, 'Suivant');

    // L'oubli du sexe ramène à la première section.
    await tapText(tester, 'Terminer');
    expect(find.text('Section 1 sur 3'), findsOneWidget);
    expect(find.text('Réponse obligatoire'), findsOneWidget);
    await tapText(tester, 'Fille');
    expect(find.text('Réponse obligatoire'), findsNothing);
    await tapText(tester, 'Suivant');
    await tapText(tester, 'Suivant');
    await tapText(tester, 'Terminer');

    // Hors ligne : la fiche attend.
    await tapText(tester, 'En attente');
    expect(find.text('Prêt'), findsOneWidget);
    await tapText(tester, 'Synchroniser maintenant');
    expect(find.textContaining('Pas de connexion'), findsOneWidget);
    expect(find.text('Prêt'), findsOneWidget);

    env.server.online = true;
    await tapText(tester, 'Synchroniser maintenant');
    expect(find.text('Synchronisé (1)'), findsOneWidget);
    final sent = env.server.responses.values.single;
    expect((sent['subject'] as Map)['external_code'], 'ENF-005');
    expect((sent['gps'] as Map)['lat'], -1.6792);
    final answers = {
      for (final a in (sent['answers'] as List).cast<Map<String, dynamic>>())
        a['form_question_id']: a['value'],
    };
    expect(answers[5], 7.5);
    expect(answers[6], 112);
    await closeApp(tester);
  });

  testWidgets('arrêt brutal : la saisie et la section sont retrouvées', (
    tester,
  ) async {
    await openApp(tester);
    await startFollowup(tester);
    await tapText(tester, 'Suivant');
    await type(tester, 'poids', '9,1');

    // Nouvelle instance de l'application sur la même base.
    await openApp(tester, loggedIn: false);
    await tapText(tester, 'Brouillons');
    await tapText(tester, 'Élodie Kahindo');
    expect(find.text('Section 2 sur 3'), findsOneWidget);
    expect(find.text('9,1'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('quitter pendant la frappe enregistre la dernière valeur', (
    tester,
  ) async {
    await openApp(tester);
    await startFollowup(tester);
    await tapText(tester, 'Suivant');
    await tester.enterText(find.byKey(const Key('input-poids')), '6');
    await tapOn(tester, find.byType(BackButton));
    final response = (await env.responses.watchAll().first).single;
    final schema = await env.surveys.loadSchema(10);
    final answers = await env.responses.loadAnswers(
      response.clientUuid,
      schema,
    );
    expect(answers['poids'], 6);
    await closeApp(tester);
  });

  testWidgets('erreur serveur affichée, corrigée, puis acceptée', (
    tester,
  ) async {
    await openApp(tester);
    final survey = (await env.surveys.findSurvey(1))!;
    final schema = await env.surveys.loadSchema(10);
    final uuid = await env.responses.createDraft(survey: survey);
    await env.responses.finalize(
      uuid,
      schema: schema,
      answers: {'sexe': 'F', 'poids': 8, 'pb': 120},
    );
    env.server.invalid[uuid] = {
      'pb': ['Valeur incohérente.'],
    };
    await tester.pumpAndSettle();
    await tapText(tester, 'Synchroniser maintenant');
    await tapText(tester, 'À corriger');
    expect(find.text('Valeur incohérente.'), findsOneWidget);
    await tapText(tester, 'Suivi nutritionnel 1');
    expect(find.text('Valeur incohérente.'), findsOneWidget);

    env.server.invalid.clear();
    await tapText(tester, 'Suivant');
    await type(tester, 'pb', '121');
    await tapText(tester, 'Suivant');
    await tapText(tester, 'Terminer');
    // L'envoi automatique prend le relais puisque le réseau est là.
    expect((await env.responses.find(uuid))!.status, SyncStatus.synced);
    await closeApp(tester);
  });

  testWidgets('une fiche prête s\'ouvre en lecture, puis se modifie', (
    tester,
  ) async {
    await openApp(tester);
    env.device.online = false;
    final survey = (await env.surveys.findSurvey(1))!;
    final uuid = await env.responses.createDraft(survey: survey);
    await env.responses.finalize(
      uuid,
      schema: await env.surveys.loadSchema(10),
      answers: {'sexe': 'F', 'poids': 8, 'pb': 120},
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'En attente');
    await tapText(tester, 'Suivi nutritionnel 1');
    expect((await env.responses.find(uuid))!.status, SyncStatus.readyToSync);
    await tapText(tester, 'Modifier la fiche');
    expect((await env.responses.find(uuid))!.status, SyncStatus.draft);
    expect(find.text('Modifier la fiche'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('nouvelle entité créée hors ligne', (tester) async {
    await openApp(tester);
    env.server.online = false;
    env.device.online = false;
    await tapText(tester, 'Suivi nutritionnel 1');
    await tapText(tester, 'Nouvelle entité');
    await tester.enterText(
      find.byKey(const Key('subject-name')),
      'Baraka Amani',
    );
    await tester.enterText(find.byKey(const Key('subject-code')), 'ENF-005');
    await tapText(tester, 'Enregistrer');
    expect(find.text('Code déjà utilisé par Élodie Kahindo'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('subject-code')), '');
    await tapText(tester, 'Enregistrer');
    expect(find.text('Baraka Amani'), findsOneWidget);
    expect(await env.responses.countUnsynced(), 1);
    await closeApp(tester);
  });

  testWidgets('session expirée : collecte possible, reconnexion proposée', (
    tester,
  ) async {
    await openApp(tester);
    env.server.tokenValid = false;
    await tapText(tester, 'Mettre à jour les enquêtes');
    await reveal(tester, find.textContaining('Session en ligne expirée'));
    await reveal(tester, find.text('Enquêtes disponibles (1)'));
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    await tapText(tester, 'Se reconnecter');
    expect(find.byKey(const Key('password')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('déconnexion : avertit des données non synchronisées', (
    tester,
  ) async {
    await openApp(tester);
    await env.responses.createDraft(survey: (await env.surveys.findSurvey(1))!);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 élément(s)'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('password')), findsOneWidget);
    expect(await env.responses.countUnsynced(), 1);
    await closeApp(tester);
  });

  testWidgets('première connexion : erreur, puis téléchargement', (
    tester,
  ) async {
    await openApp(tester, loggedIn: false);
    Future<void> login(String password, {required Finder then}) async {
      await tester.enterText(find.byKey(const Key('email')), 'agent@ong.test');
      await tester.enterText(find.byKey(const Key('password')), password);
      await tapOn(tester, find.widgetWithText(FilledButton, 'Se connecter'));
      // L'empreinte du mot de passe se calcule dans un isolat, plus ou moins
      // vite selon la charge de la machine.
      for (var i = 0; i < 400 && then.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    final error = find.text('E-mail ou mot de passe incorrect.');
    await login('mauvais', then: error);
    expect(error, findsOneWidget);
    await login('secret', then: find.text('Enquêtes disponibles (1)'));
    await reveal(tester, find.text('Enquêtes disponibles (1)'));
    await closeApp(tester);
  });

  test('envoi automatique : réseau, batterie et préférence', () async {
    await env.auth.login('agent@ong.test', 'secret');
    await env.sync.pull();
    final uuid = await env.responses.createDraft(
      survey: (await env.surveys.findSurvey(1))!,
    );
    await env.responses.finalize(
      uuid,
      schema: await env.surveys.loadSchema(10),
      answers: {'sexe': 'F'},
    );
    final auto = env.services.autoSync;
    env.device.lowBattery = true;
    await auto.trigger();
    env.device.lowBattery = false;
    await auto.setEnabled(false);
    await auto.trigger();
    expect(env.server.responses, isEmpty);
    await auto.setEnabled(true);
    await pumpEventQueue(times: 200);
    expect(env.server.responses, hasLength(1));
    await env.dispose();
  });
}
