import 'json_utils.dart';

enum ConditionOperator {
  equals('equals'),
  notEquals('not_equals'),
  isIn('in'),
  greaterThan('gt'),
  lessThan('lt'),
  contains('contains'),
  isAnswered('is_answered');

  const ConditionOperator(this.wire);
  final String wire;

  static ConditionOperator parse(Object? value) => values.firstWhere(
    (o) => o.wire == value,
    orElse: () =>
        throw FormatException('Opérateur de condition inconnu : $value'),
  );
}

enum ConditionAction {
  show('show'),
  hide('hide'),
  require('require'),
  jumpTo('jump_to');

  const ConditionAction(this.wire);
  final String wire;

  static ConditionAction parse(Object? value) => values.firstWhere(
    (a) => a.wire == value,
    orElse: () =>
        throw FormatException('Action de condition inconnue : $value'),
  );
}

/// Règle portée par une question : « si [sourceCode] [operator] [expected]
/// alors [action] sur cette question ». Pour `jump_to`, la question porteuse est
/// l'arrivée du saut.
class QuestionConditionModel {
  const QuestionConditionModel({
    required this.sourceCode,
    required this.operator,
    required this.action,
    this.expected,
    this.group = 0,
  });

  final String sourceCode;
  final ConditionOperator operator;
  final ConditionAction action;
  final String? expected;

  /// Les règles d'un même groupe se cumulent (ET) ; un seul groupe vrai suffit
  /// (OU).
  final int group;

  factory QuestionConditionModel.fromJson(
    Map<String, dynamic> json,
    Map<int, String> codesById,
  ) {
    final sourceId = asInt(json['source_question_id']);
    return QuestionConditionModel(
      sourceCode:
          codesById[sourceId] ??
          (throw FormatException(
            'Condition : question source $sourceId introuvable',
          )),
      operator: ConditionOperator.parse(json['operator']),
      action: ConditionAction.parse(json['action']),
      expected: json['comparison_value']?.toString(),
      group: asInt(json['logic_group']) ?? 0,
    );
  }
}

/// Condition d'affichage d'une section entière (`visibility_rule`).
class SectionVisibilityRule {
  const SectionVisibilityRule({required this.conditions, this.any = false});

  final List<({String code, ConditionOperator operator, String? expected})>
  conditions;

  /// `logic: "any"` : une condition vraie suffit. Sinon, toutes.
  final bool any;

  static SectionVisibilityRule? fromJson(Map<String, dynamic> json) {
    final conditions = asMapList(json['conditions']);
    if (conditions.isEmpty) return null;
    return SectionVisibilityRule(
      any: json['logic'] == 'any',
      conditions: [
        for (final item in conditions)
          (
            code:
                asText(item['question_code']) ??
                (throw const FormatException('Section : condition sans code')),
            operator: ConditionOperator.parse(item['operator']),
            expected: item['value']?.toString(),
          ),
      ],
    );
  }
}
