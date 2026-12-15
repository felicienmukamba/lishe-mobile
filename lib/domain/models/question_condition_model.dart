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

/// Règle conditionnelle : « si [sourceCode] [operator] [value] alors [action]
/// sur la question ou la section cible ».
class QuestionConditionModel {
  const QuestionConditionModel({
    required this.sourceCode,
    required this.operator,
    required this.action,
    this.value,
    this.targetQuestionCode,
    this.targetSectionCode,
    this.matchAny = false,
  });

  /// Cible spéciale de `jump_to` : saute jusqu'à la fin du formulaire.
  static const endOfForm = 'end';

  final String sourceCode;
  final ConditionOperator operator;
  final ConditionAction action;
  final Object? value;
  final String? targetQuestionCode;
  final String? targetSectionCode;

  /// `logic: "or"` : une seule règle vraie suffit parmi celles de même action
  /// visant la même cible. Par défaut, toutes doivent être vraies.
  final bool matchAny;

  /// [ownerCode] est la question qui porte la règle lorsqu'elle est imbriquée :
  /// cible implicite de show/hide/require, source implicite de jump_to.
  factory QuestionConditionModel.fromJson(
    Map<String, dynamic> json, {
    required Map<int, String> questionCodesById,
    required Map<int, String> sectionCodesById,
    String? ownerCode,
    String? ownerSectionCode,
  }) {
    String? resolve(String prefix, Map<int, String> codesById) {
      final code = asText(json['${prefix}_code']);
      if (code != null) return code;
      final rawId = json['${prefix}_id'];
      if (rawId == null) return null;
      return codesById[asInt(rawId)] ??
          (throw FormatException(
            'Condition : ${prefix}_id $rawId introuvable',
          ));
    }

    final action = ConditionAction.parse(json['action']);
    final isJump = action == ConditionAction.jumpTo;
    final source =
        resolve('source_question', questionCodesById) ??
        (isJump ? ownerCode : null) ??
        (throw const FormatException('Condition sans question source'));
    var targetQuestion = resolve('target_question', questionCodesById);
    var targetSection = resolve('target_section', sectionCodesById);
    if (targetQuestion == null && targetSection == null) {
      if (isJump) {
        throw const FormatException('Condition jump_to sans cible');
      }
      targetQuestion = ownerCode;
      targetSection = ownerSectionCode;
      if (targetQuestion == null && targetSection == null) {
        throw const FormatException('Condition sans cible');
      }
    }

    return QuestionConditionModel(
      sourceCode: source,
      operator: ConditionOperator.parse(json['operator']),
      action: action,
      value: json['value'],
      targetQuestionCode: targetQuestion,
      targetSectionCode: targetSection,
      matchAny: asText(json['logic'])?.toLowerCase() == 'or',
    );
  }
}
