import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/domain/models/survey_schema.dart';
import 'package:mobile/domain/services/expression_evaluator.dart';
import 'package:mobile/domain/services/form_engine_service.dart';

final _day = DateTime(2026, 12, 15);

Map<String, dynamic> q(
  int id,
  String code,
  String type, [
  Map<String, dynamic> extra = const {},
]) => {'id': id, 'code': code, 'type': type, 'label': code, ...extra};

SurveySchema schemaOf(
  List<Map<String, dynamic>> questions, [
  List<Map<String, dynamic>> conditions = const [],
]) => SurveySchema.fromJson({
  'sections': [
    {'id': 1, 'code': 'A', 'title': 'A', 'questions': questions},
  ],
  'question_conditions': conditions,
});

void main() {
  final engine = FormEngineService();
  FormEvaluation eval(SurveySchema s, Map<String, Object?> answers) =>
      engine.evaluate(s, answers, referenceDate: _day);
  List<String> issues(SurveySchema s, Map<String, Object?> answers) => [
    for (final i in engine.validate(s, eval(s, answers), referenceDate: _day))
      '${i.questionCode}: ${i.message}',
  ];

  group('Expression', () {
    Object? run(String formula, [Map<String, Object?> values = const {}]) =>
        Expression.parse(formula)
            .evaluate(ExpressionContext(values: values, today: '2026-12-15'));

    test('priorités, puissance et moins unaire', () {
      expect(run('1 + 2 * 3'), 7);
      expect(run('(1 + 2) * 3'), 9);
      expect(run('-2 ^ 2'), -4);
      expect(run('2 ^ -1'), 0.5);
      expect(run('10 - 3 - 2'), 5);
      expect(run('10-3'), 7);
    });

    test('IMC et références accentuées', () {
      final values = {'poids': 60, 'taille_cm': 165, 'âge': 4};
      expect(run(r'round(${poids} / ({taille_cm}/100)^2, 1)', values), 22.0);
      expect(run('âge * 12', values), 48);
    });

    test('donnée manquante ou division par zéro : résultat vide', () {
      expect(run('{a} + 1'), isNull);
      expect(run('1 / 0'), isNull);
      expect(run("if({pb} < 115, 'MAS', 'Normal')"), isNull);
      expect(run("if(115 < 115, 'MAS', 'Normal')"), 'Normal');
      expect(run('coalesce({a}, 0) + 1'), 1);
      expect(run('sum({a}, 2, 3)'), 5);
    });

    test('âges calés sur la date de collecte', () {
      expect(run("age_months('2025-12-16')"), 11);
      expect(run("age_months('2025-12-15')"), 12);
      expect(run("age_years('2000-12-16')"), 25);
      expect(run("days_between('2026-03-28', '2026-03-30')"), 2);
    });

    test('sélections multiples', () {
      final values = {
        'aliments': ['1', '3'],
      };
      expect(run("selected({aliments}, '3')", values), true);
      expect(run('count_selected({aliments})', values), 2);
      expect(run('sum({aliments})', values), 4);
    });

    test('formules invalides refusées', () {
      for (final f in ['1 +', 'foo(1)', '(1', '1 2', 'round()', '{a', '']) {
        expect(() => Expression.parse(f), throwsFormatException, reason: f);
      }
    });
  });

  group('Conditions', () {
    Map<String, dynamic> rule(
      String source,
      String op,
      Object? value,
      String action,
      String target, [
      String? logic,
    ]) => {
      'source_question_code': source,
      'operator': op,
      'value': value,
      'action': action,
      'target_question_code': target,
      'logic': ?logic,
    };

    test('opérateurs', () {
      void check(String op, Object? expected, Object? actual, bool result) {
        final s = schemaOf(
          [q(1, 'a', 'short_text'), q(2, 'b', 'short_text')],
          [rule('a', op, expected, 'show', 'b')],
        );
        expect(
          eval(s, {'a': actual}).visibleQuestions.contains('b'),
          result,
          reason: '$actual $op $expected',
        );
      }

      check('equals', 1, '1', true);
      check('equals', '5', 5, true);
      check('equals', 'true', true, true);
      check('equals', '01', '1', false);
      check('not_equals', 'x', 'y', true);
      check('not_equals', 'x', null, false);
      check('in', ['a', 'b'], 'b', true);
      check('in', 'a, b', 'b', true);
      check('in', '["a","b"]', ['c', 'b'], true);
      check('gt', 5, 6, true);
      check('gt', '2026-01-01', '2026-02-01', true);
      check('lt', 5, null, false);
      check('contains', 'b', ['a', 'b'], true);
      check('contains', 'RIZ', 'du riz', true);
      check('is_answered', null, 'x', true);
      check('is_answered', false, null, true);
      check('is_answered', null, '  ', false);
    });

    test('masquer une source masque ses dépendants en cascade', () {
      final s = schemaOf(
        [
          q(1, 'sexe', 'short_text'),
          q(2, 'enceinte', 'boolean'),
          q(3, 'mois', 'number', {'is_required': true}),
        ],
        [
          rule('sexe', 'equals', 'F', 'show', 'enceinte'),
          rule('enceinte', 'equals', true, 'show', 'mois'),
        ],
      );
      expect(eval(s, {'sexe': 'F', 'enceinte': true}).visibleQuestions, {
        'sexe',
        'enceinte',
        'mois',
      });
      final hidden = eval(s, {'sexe': 'M', 'enceinte': true, 'mois': 4});
      expect(hidden.visibleQuestions, {'sexe'});
      expect(hidden.answers, {'sexe': 'M'});
      expect(issues(s, {'sexe': 'M', 'enceinte': true}), isEmpty);
    });

    test('logique ET par défaut, OU sur demande', () {
      final questions = [
        q(1, 'a', 'number'),
        q(2, 'b', 'number'),
        q(3, 'c', 'number'),
      ];
      bool shown(String? logic) => eval(
        schemaOf(questions, [
          rule('a', 'equals', 1, 'show', 'c', logic),
          rule('b', 'equals', 1, 'show', 'c', logic),
        ]),
        {'a': 1, 'b': 2},
      ).visibleQuestions.contains('c');
      expect(shown(null), false);
      expect(shown('or'), true);
    });

    test('require', () {
      final s = schemaOf(
        [q(1, 'a', 'boolean'), q(2, 'b', 'short_text')],
        [rule('a', 'equals', true, 'require', 'b')],
      );
      expect(issues(s, {'a': false}), isEmpty);
      expect(issues(s, {'a': true}), ['b: Réponse obligatoire']);
    });

    test('jump_to saute vers l\'avant, ou jusqu\'à la fin', () {
      final questions = [
        for (final (i, code) in ['a', 'b', 'c', 'd'].indexed)
          q(i + 1, code, 'short_text'),
      ];
      Set<String> visible(String target, String source) => eval(
        schemaOf(questions, [rule(source, 'equals', 'x', 'jump_to', target)]),
        {'a': 'x', 'b': '1', 'c': 'x'},
      ).visibleQuestions;
      expect(visible('d', 'a'), {'a', 'd'});
      expect(visible('end', 'a'), {'a'});
      expect(visible('b', 'c'), {'a', 'b', 'c', 'd'}, reason: 'saut arrière');
    });

    test('règles imbriquées, références par id, section entière', () {
      final s = SurveySchema.fromJson({
        'sections': [
          {
            'id': 10,
            'title': 'Un',
            'questions': [
              q(1, 'a', 'boolean'),
              q(2, 'b', 'short_text', {
                'conditions': [
                  {
                    'source_question_id': '1',
                    'operator': 'equals',
                    'value': true,
                    'action': 'hide',
                  },
                ],
              }),
            ],
          },
          {
            'id': 20,
            'title': 'Deux',
            'questions': [q(3, 'c', 'short_text')],
          },
        ],
        'question_conditions': [
          {
            'source_question_id': 1,
            'operator': 'equals',
            'value': true,
            'action': 'show',
            'target_section_id': 20,
          },
        ],
      });
      expect(eval(s, {'a': true}).visibleQuestions, {'a', 'c'});
      expect(eval(s, {'a': false}).visibleQuestions, {'a', 'b'});
      expect(eval(s, {'a': false}).visibleSections, [0]);
    });

    test('calcul en chaîne défini dans le désordre', () {
      final s = schemaOf(
        [
          q(1, 'classe', 'calculated', {'formula': "if({imc}<18.5,'M','N')"}),
          q(2, 'imc', 'calculated', {'formula': '{p}/pow({t}/100,2)'}),
          q(3, 'p', 'decimal'),
          q(4, 't', 'number'),
          q(5, 'suite', 'short_text'),
        ],
        [rule('classe', 'equals', 'M', 'show', 'suite')],
      );
      final e = eval(s, {'p': 45, 't': 170});
      expect(e.answers['classe'], 'M');
      expect(e.visibleQuestions, contains('suite'));
      expect(eval(s, {}).answers, isEmpty);
    });

    test('schéma circulaire : se termine', () {
      final s = schemaOf(
        [q(1, 'a', 'short_text'), q(2, 'b', 'short_text')],
        [
          rule('b', 'is_answered', false, 'show', 'a'),
          rule('a', 'is_answered', true, 'show', 'b'),
        ],
      );
      eval(s, {'a': 'x', 'b': 'y'});
    });
  });

  group('Validation', () {
    test('bornes, entiers, nombres mal saisis', () {
      final s = schemaOf([
        q(1, 'muac', 'number', {
          'validation_rules_json': {'min': 60, 'max': 250},
        }),
        q(2, 'poids', 'decimal', {
          'validation_rules_json': '{"min":"0.5","message":"Poids suspect"}',
        }),
      ]);
      expect(issues(s, {}), isEmpty);
      expect(issues(s, {'muac': 60, 'poids': 0.5}), isEmpty);
      expect(issues(s, {'muac': 59}), [
        'muac: La valeur doit être entre 60 et 250',
      ]);
      expect(issues(s, {'muac': 100.5}), ['muac: Nombre entier attendu']);
      expect(issues(s, {'muac': '1-2'}), ['muac: Nombre invalide']);
      expect(issues(s, {'poids': 0.1}), ['poids: Poids suspect']);
    });

    test('dates, texte et sélection', () {
      final s = schemaOf([
        q(1, 'naissance', 'date', {
          'validation_rules_json': {'max_date': 'today'},
        }),
        q(2, 'tel', 'short_text', {
          'validation_rules_json': {'pattern': r'^\d{10}$'},
        }),
        q(3, 'choix', 'multiple_choice', {
          'options': [
            {'value': 1, 'label': 'Un'},
            {'value': 2, 'label': 'Deux'},
          ],
          'validation_rules_json': {'max_selected': 1},
        }),
      ]);
      expect(issues(s, {'naissance': '2026-12-15'}), isEmpty);
      expect(issues(s, {'naissance': '2026-12-16'}), [
        'naissance: Date postérieure au 15/12/2026',
      ]);
      expect(issues(s, {'tel': '12'}), ['tel: Format invalide']);
      expect(
        issues(s, {
          'choix': ['1', '2'],
        }),
        ['choix: Sélectionnez au plus 1 réponse(s)'],
      );
    });
  });

  test('schémas incohérents refusés', () {
    void refused(
      List<Map<String, dynamic>> questions, [
      List<Map<String, dynamic>> conditions = const [],
    ]) => expect(
      () => engine.checkSchema(schemaOf(questions, conditions)),
      throwsFormatException,
    );
    refused([]);
    refused([q(1, 'a', 'hologram')]);
    refused([q(1, 'a', 'single_choice')]);
    refused([q(1, 'a', 'calculated')]);
    refused([q(1, 'a', 'number'), q(2, 'a', 'number')]);
    refused([
      q(1, 'a', 'calculated', {'formula': '{inconnu} + 1'}),
    ]);
    refused(
      [q(1, 'a', 'number')],
      [
        {
          'source_question_code': 'zzz',
          'operator': 'equals',
          'action': 'show',
          'target_question_code': 'a',
        },
      ],
    );
  });
}
