import 'json_utils.dart';
import 'question_condition_model.dart';

enum QuestionType {
  shortText('short_text'),
  longText('long_text'),
  number('number'),
  decimal('decimal'),
  singleChoice('single_choice'),
  multipleChoice('multiple_choice'),
  dropdown('dropdown'),
  date('date'),
  time('time'),
  boolean('boolean'),
  ratingLikert('rating_likert'),
  gps('gps'),
  photo('photo'),
  calculated('calculated');

  const QuestionType(this.wire);
  final String wire;

  bool get isText => this == shortText || this == longText;
  bool get isNumeric => this == number || this == decimal;
  bool get hasOptions =>
      this == singleChoice || this == multipleChoice || this == dropdown;

  /// Un type inconnu rend le formulaire inutilisable : mieux vaut le refuser au
  /// téléchargement que collecter des fiches incomplètes sans le signaler.
  static QuestionType parse(Object? value) => values.firstWhere(
    (t) => t.wire == value,
    orElse: () => throw FormatException('Type de question inconnu : $value'),
  );
}

class QuestionOption {
  const QuestionOption({required this.value, required this.label, this.weight});

  final String value;
  final String label;

  /// Poids de l'option dans les formules et les seuils d'alerte.
  final double? weight;

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    final value =
        asText(json['value']) ??
        (throw const FormatException('Option sans valeur'));
    return QuestionOption(
      value: value,
      label: asText(json['label']) ?? value,
      weight: asDouble(json['score_weight']),
    );
  }
}

/// Seuil d'alerte, ex. « MUAC < 115 : malnutrition aiguë sévère ». Il informe
/// l'enquêteur sans bloquer la saisie.
class QuestionAlert {
  const QuestionAlert({
    required this.operator,
    required this.threshold,
    required this.label,
    required this.isCritical,
  });

  final ConditionOperator operator;
  final double threshold;
  final String label;
  final bool isCritical;

  bool matches(double score) => switch (operator) {
    ConditionOperator.greaterThan => score > threshold,
    ConditionOperator.equals => score == threshold,
    _ => score < threshold,
  };

  static QuestionAlert? fromJson(Map<String, dynamic> json) {
    final threshold = asDouble(json['value']);
    final label = asText(json['label']);
    if (threshold == null || label == null) return null;
    return QuestionAlert(
      operator: ConditionOperator.parse(json['operator']),
      threshold: threshold,
      label: label,
      isCritical: json['level'] == 'critical',
    );
  }
}

/// Contraintes issues de `validation_rules`.
class ValidationRules {
  const ValidationRules({
    this.min,
    this.max,
    this.minLength,
    this.maxLength,
    this.pattern,
    this.minSelections,
    this.maxSelections,
    this.minDate,
    this.maxDate,
    this.unit,
    this.scaleMinLabel,
    this.scaleMaxLabel,
    this.alerts = const [],
  });

  final double? min;
  final double? max;
  final int? minLength;
  final int? maxLength;
  final RegExp? pattern;
  final int? minSelections;
  final int? maxSelections;

  /// `YYYY-MM-DD` ou `today` (date de collecte de la fiche).
  final String? minDate;
  final String? maxDate;
  final String? unit;
  final String? scaleMinLabel;
  final String? scaleMaxLabel;
  final List<QuestionAlert> alerts;

  factory ValidationRules.fromJson(Map<String, dynamic> json) =>
      ValidationRules(
        min: asDouble(json['min']),
        max: asDouble(json['max']),
        minLength: asInt(json['min_length']),
        maxLength: asInt(json['max_length']),
        pattern: _pattern(asText(json['pattern'])),
        minSelections: asInt(json['min_selections']),
        maxSelections: asInt(json['max_selections']),
        minDate: asText(json['min_date']),
        maxDate: asText(json['max_date']),
        unit: asText(json['unit']),
        scaleMinLabel: asText(json['scale_min_label']),
        scaleMaxLabel: asText(json['scale_max_label']),
        alerts: [
          for (final alert in asMapList(json['alerts']))
            ?QuestionAlert.fromJson(alert),
        ],
      );

  /// Comme au serveur, le motif doit couvrir tout le texte. Certaines syntaxes
  /// PHP n'existent pas en Dart : le contrôle n'a alors lieu qu'à l'envoi.
  static RegExp? _pattern(String? source) {
    if (source == null) return null;
    for (final unicode in const [true, false]) {
      try {
        return RegExp('^(?:$source)\$', unicode: unicode);
      } on FormatException {
        continue;
      }
    }
    return null;
  }
}

class FormQuestionModel {
  const FormQuestionModel({
    required this.id,
    required this.code,
    required this.type,
    required this.label,
    this.hint,
    this.isRequired = false,
    this.options = const [],
    this.rules = const ValidationRules(),
    this.conditions = const [],
    this.formula,
  });

  final int id;

  /// Identifiant stable, utilisé par les conditions et les formules.
  final String code;
  final QuestionType type;
  final String label;
  final String? hint;
  final bool isRequired;
  final List<QuestionOption> options;
  final ValidationRules rules;
  final List<QuestionConditionModel> conditions;

  /// Formule des questions `calculated`.
  final String? formula;

  String? get unit => rules.unit;

  /// Bornes de l'échelle `rating_likert`.
  int get ratingMin => (rules.min ?? 1).toInt();
  int get ratingMax => (rules.max ?? 5).toInt();

  String optionLabel(String value) =>
      options.where((o) => o.value == value).firstOrNull?.label ?? value;

  factory FormQuestionModel.fromJson(
    Map<String, dynamic> json,
    Map<int, String> codesById,
  ) {
    final id = requireInt(json['id'], 'question.id');
    final code = codesById[id]!;
    final type = QuestionType.parse(json['question_type']);
    final options = [
      for (final option in asMapList(json['options']))
        QuestionOption.fromJson(option),
    ];
    final formula = asText(json['calculation_formula']);
    if (type.hasOptions && options.isEmpty) {
      throw FormatException('Question « $code » : aucune option de réponse');
    }
    if (type == QuestionType.calculated && formula == null) {
      throw FormatException('Question calculée « $code » sans formule');
    }
    return FormQuestionModel(
      id: id,
      code: code,
      type: type,
      label: asText(json['label']) ?? code,
      hint: asText(json['help_text']),
      isRequired: asBool(json['is_required']),
      options: options,
      rules: ValidationRules.fromJson(asMap(json['validation_rules'])),
      conditions: [
        for (final condition in asMapList(json['conditions']))
          QuestionConditionModel.fromJson(condition, codesById),
      ],
      formula: formula,
    );
  }
}
