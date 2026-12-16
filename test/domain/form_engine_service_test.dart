import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/domain/models/question_condition_model.dart';
import 'package:mobile/domain/models/survey_schema.dart';
import 'package:mobile/domain/services/expression_evaluator.dart';
import 'package:mobile/domain/services/form_engine_service.dart';
import 'package:mobile/domain/services/value_ops.dart';

import '../support/demo_survey.dart';

final _day = DateTime(2026, 12, 15);

SurveySchema schemaOf(List<Map<String, dynamic>> questions) =>
    SurveySchema.fromJson({
      'schema_format': 1,
      'sections': [section('A', questions)],
    });

void main() {
  final engine = FormEngineService();
  Set<String> visible(SurveySchema s, Map<String, Object?> answers) =>
      engine.evaluate(s, answers).visibleQuestions;
  List<String> issues(SurveySchema s, Map<String, Object?> answers) => [
    for (final i in engine.validate(
      s,
      engine.evaluate(s, answers),
      referenceDate: _day,
    ))
      '${i.questionCode}: ${i.message}',
  ];

  // Résultats attendus : ceux de FormulaEvaluator.php.
  group('Formules', () {
    double? run(String formula, [Map<String, double?> values = const {}]) =>
        Expression.parse(formula).evaluate(values);

    test('priorités, puissance et moins unaire', () {
      expect(run('1 + 2 * 3'), 7);
      expect(run('(1 + 2) * 3'), 9);
      expect(run('-2 ^ 2'), -4);
      expect(run('2 ^ -1'), 0.5);
      expect(run('2 ^ 3 ^ 2'), 512);
      expect(run('10-3-2'), 5);
    });

    test('IMC et arrondi', () {
      final values = {'p': 8.4, 't': 72.5};
      expect(run('round({p} / ({ t } / 100) ^ 2, 1)', values), 16.0);
      expect(run('round(1.005, 2)'), 1.01);
      expect(run('round(-2.5)'), -3);
      expect(run('round(1250, -2)'), 1300);
    });

    test('variable absente : résultat vide, sauf sum et coalesce', () {
      expect(run('{a} + 1'), isNull);
      expect(run('1 / 0'), isNull);
      expect(run('sqrt(-1)'), isNull);
      expect(run('min({a}, 2)'), isNull);
      expect(run('max(1, 3, 2)'), 3);
      expect(run('sum({a}, 2, 3)'), 5);
      expect(run('sum({a})'), isNull);
      expect(run('coalesce({a}, 0) + 1'), 1);
    });

    test('comparaisons en 1 ou 0, et if', () {
      expect(run('3 >= 3'), 1);
      expect(run('3 != 3'), 0);
      expect(run('if({pb} < 115, 2, 1)', {'pb': 114}), 2);
      expect(run('if({pb} < 115, 2, 1)', {'pb': 115}), 1);
      expect(run('if({pb} < 115, 2, 1)'), isNull);
    });

    test('formules invalides refusées', () {
      for (final f in [
        '1 +', 'foo(1)', '(1', '1 2', 'round()', '{a', '', 'if(1, 2)', "'a'", //
      ]) {
        expect(() => Expression.parse(f), throwsFormatException, reason: f);
      }
    });
  });

  // Résultats attendus : ceux de ConditionMatcher.php.
  test('opérateurs de condition', () {
    void check(String op, String? expected, Object? value, bool result) =>
        expect(
          conditionMatches(ConditionOperator.parse(op), value, expected),
          result,
          reason: '$value $op $expected',
        );

    check('equals', '1', '1', true);
    check('equals', '5', 5.0, true);
    check('equals', 'true', true, true);
    check('equals', 'false', false, true);
    check('equals', '01', '1', true);
    check('equals', 'a', ['a'], true);
    check('equals', 'a', ['a', 'b'], false);
    check('equals', 'x', null, false);
    check('not_equals', 'x', 'y', true);
    check('not_equals', 'x', null, true);
    check('in', 'a, b', 'b', true);
    check('in', 'a,b', ['c', 'b'], true);
    check('gt', '5', 6, true);
    check('gt', '5', 5, false);
    check('gt', '2026-01-01', '2026-02-01', false);
    check('gt', '0', true, false);
    check('lt', '5', null, false);
    check('contains', 'b', ['a', 'b'], true);
    check('contains', 'RIZ', 'du riz', true);
    check('is_answered', null, 'x', true);
    check('is_answered', null, '  ', false);
    check('is_answered', null, false, true);
  });

  group('Conditions', () {
    test('masquer une source masque ses dépendants en cascade', () {
      final s = schemaOf([
        question(1, 'sexe', 'short_text'),
        question(
          2,
          'enceinte',
          'boolean',
          conditions: [condition(1, 'equals', 'F', 'show')],
        ),
        question(
          3,
          'mois',
          'number',
          required: true,
          conditions: [condition(2, 'equals', 'true', 'show')],
        ),
      ]);
      expect(visible(s, {'sexe': 'F', 'enceinte': true}), hasLength(3));
      final hidden = engine.evaluate(s, {
        'sexe': 'M',
        'enceinte': true,
        'mois': 4,
      });
      expect(hidden.visibleQuestions, {'sexe'});
      expect(hidden.answers, {'sexe': 'M'});
      expect(issues(s, {'sexe': 'M', 'enceinte': true}), isEmpty);
    });

    test('ET dans un groupe, OU entre les groupes', () {
      bool shown(int group) => visible(
        schemaOf([
          question(1, 'a', 'number'),
          question(2, 'b', 'number'),
          question(
            3,
            'c',
            'number',
            conditions: [
              condition(1, 'equals', '1', 'show'),
              condition(2, 'equals', '1', 'show', group),
            ],
          ),
        ]),
        {'a': 1, 'b': 2},
      ).contains('c');
      expect(shown(0), false);
      expect(shown(1), true);
    });

    test('hide et require', () {
      final s = schemaOf([
        question(1, 'a', 'boolean'),
        question(
          2,
          'b',
          'short_text',
          conditions: [condition(1, 'equals', 'true', 'require')],
        ),
        question(
          3,
          'c',
          'short_text',
          required: true,
          conditions: [condition(1, 'equals', 'true', 'hide')],
        ),
      ]);
      expect(issues(s, {'a': true}), ['b: Réponse obligatoire']);
      expect(issues(s, {'a': false}), ['c: Réponse obligatoire']);
    });

    test('jump_to : la question porteuse est l\'arrivée du saut', () {
      final s = schemaOf([
        question(1, 'a', 'short_text'),
        question(2, 'b', 'short_text'),
        question(3, 'c', 'short_text'),
        question(
          4,
          'd',
          'short_text',
          conditions: [
            condition(1, 'equals', 'x', 'jump_to'),
            condition(2, 'equals', 'y', 'jump_to'),
          ],
        ),
      ]);
      // Le saut part de la dernière source du groupe, ici « b ».
      expect(visible(s, {'a': 'x', 'b': 'y'}), {'a', 'b', 'd'});
      expect(visible(s, {'a': 'x', 'b': 'z'}), {'a', 'b', 'c', 'd'});
    });

    test('section entière, toutes les conditions ou une seule', () {
      FormEvaluation run(String logic) => engine.evaluate(
        SurveySchema.fromJson({
          'sections': [
            section('Un', [
              question(1, 'a', 'number'),
              question(2, 'b', 'number'),
            ]),
            section(
              'Deux',
              [question(3, 'c', 'short_text')],
              visibility: {
                'logic': logic,
                'conditions': [
                  {'question_code': 'a', 'operator': 'gt', 'value': '5'},
                  {'question_code': 'b', 'operator': 'gt', 'value': '5'},
                ],
              },
            ),
          ],
        }),
        {'a': 6, 'b': 1},
      );
      expect(run('all').visibleSections, [0]);
      expect(run('any').visibleSections, [0, 1]);
    });

    test('calculs : poids des options, booléens, calculs en chaîne', () {
      final s = schemaOf([
        question(
          1,
          'eau',
          'dropdown',
          options: [('robinet', 'Robinet', 3), ('riviere', 'Rivière', 0)],
        ),
        question(
          2,
          'aliments',
          'multiple_choice',
          options: [('a', 'A', 1), ('b', 'B', 1.5), ('c', 'C', 1)],
        ),
        question(3, 'savon', 'boolean'),
        question(
          4,
          'score',
          'calculated',
          formula: '{eau} + {aliments} + {savon}',
        ),
        question(5, 'double', 'calculated', formula: '{score} * 2'),
        question(
          6,
          'suite',
          'short_text',
          conditions: [condition(5, 'gt', '12', 'show')],
        ),
      ]);
      final e = engine.evaluate(s, {
        'eau': 'robinet',
        'aliments': ['a', 'b'],
        'savon': true,
      });
      expect(e.answers['score'], 6.5);
      expect(e.answers['double'], 13);
      expect(e.visibleQuestions, contains('suite'));
      expect(engine.evaluate(s, {}).answers, isEmpty);
    });
  });

  test('alertes : premier seuil franchi', () {
    final pb = SurveySchema.fromJson(demoSchema).questionsByCode['pb']!;
    String? alert(Object? value) =>
        FormEngineService.alertFor(pb, value)?.label;
    expect(alert(114), 'Malnutrition sévère');
    expect(alert(115), 'Malnutrition modérée');
    expect(alert(125), isNull);
    expect(alert(null), isNull);
  });

  group('Validation', () {
    test('bornes, entiers, nombres mal saisis', () {
      final s = schemaOf([
        question(1, 'muac', 'number', rules: {'min': 60, 'max': 250}),
        question(2, 'poids', 'decimal', rules: {'min': '0.5'}),
      ]);
      expect(issues(s, {}), isEmpty);
      expect(issues(s, {'muac': 60, 'poids': 0.5}), isEmpty);
      expect(issues(s, {'muac': 59}), [
        'muac: La valeur doit être entre 60 et 250',
      ]);
      expect(issues(s, {'muac': 100.5}), ['muac: Nombre entier attendu']);
      expect(issues(s, {'muac': '1-2'}), ['muac: Nombre invalide']);
      expect(issues(s, {'poids': 0.1}), ['poids: Minimum : 0.5']);
    });

    test('dates, texte et sélection', () {
      final s = schemaOf([
        question(1, 'naissance', 'date', rules: {'max_date': 'today'}),
        question(2, 'tel', 'short_text', rules: {'pattern': r'\d{10}'}),
        question(
          3,
          'choix',
          'multiple_choice',
          options: [('1', 'Un', null), ('2', 'Deux', null)],
          rules: {'max_selections': 1},
        ),
        // Syntaxe PHP sans équivalent en Dart : contrôlée à l'envoi.
        question(4, 'php', 'short_text', rules: {'pattern': r'(?>a+)b'}),
      ]);
      expect(issues(s, {'naissance': '2026-12-15', 'php': 'zz'}), isEmpty);
      expect(issues(s, {'naissance': '2026-12-16'}), [
        'naissance: Date postérieure au 15/12/2026',
      ]);
      expect(issues(s, {'tel': '0123456789'}), isEmpty);
      expect(issues(s, {'tel': '01234567890'}), ['tel: Format invalide']);
      expect(
        issues(s, {
          'choix': ['1', '2'],
        }),
        ['choix: Sélectionnez au plus 1 réponse(s)'],
      );
    });
  });

  test('schémas incohérents refusés', () {
    void refused(List<Map<String, dynamic>> questions) => expect(
      () => engine.checkSchema(schemaOf(questions)),
      throwsFormatException,
    );
    refused([]);
    refused([question(1, 'a', 'hologram')]);
    refused([question(1, 'a', 'single_choice')]);
    refused([question(1, 'a', 'calculated')]);
    refused([question(1, 'a', 'number'), question(2, 'a', 'number')]);
    refused([question(1, 'a', 'calculated', formula: '{inconnu} + 1')]);
    refused([
      question(
        1,
        'a',
        'number',
        conditions: [condition(99, 'equals', '1', 'show')],
      ),
    ]);
    expect(
      () => SurveySchema.fromJson({...demoSchema, 'schema_format': 2}),
      throwsFormatException,
    );
  });
}
