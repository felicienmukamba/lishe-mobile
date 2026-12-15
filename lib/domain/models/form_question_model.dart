import 'json_utils.dart';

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
  const QuestionOption({required this.value, required this.label});

  final String value;
  final String label;

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    final value =
        asText(json['value']) ??
        asText(json['code']) ??
        (throw const FormatException('Option sans valeur'));
    return QuestionOption(value: value, label: asText(json['label']) ?? value);
  }
}

/// Contraintes issues de `validation_rules_json`.
class ValidationRules {
  const ValidationRules({
    this.min,
    this.max,
    this.minLength,
    this.maxLength,
    this.pattern,
    this.minSelected,
    this.maxSelected,
    this.minDate,
    this.maxDate,
    this.maxAccuracy,
    this.message,
  });

  final double? min;
  final double? max;
  final int? minLength;
  final int? maxLength;
  final RegExp? pattern;
  final int? minSelected;
  final int? maxSelected;

  /// `YYYY-MM-DD` ou `today` (date de collecte de la fiche).
  final String? minDate;
  final String? maxDate;

  /// Précision GPS maximale acceptée, en mètres.
  final double? maxAccuracy;

  /// Message personnalisé affiché à la place du message par défaut.
  final String? message;

  factory ValidationRules.fromJson(Map<String, dynamic> json) {
    final pattern = asText(json['pattern']);
    return ValidationRules(
      min: asDouble(json['min']),
      max: asDouble(json['max']),
      minLength: asInt(json['min_length']),
      maxLength: asInt(json['max_length']),
      pattern: pattern == null ? null : RegExp(pattern),
      minSelected: asInt(json['min_selected']),
      maxSelected: asInt(json['max_selected']),
      minDate: asText(json['min_date']),
      maxDate: asText(json['max_date']),
      maxAccuracy: asDouble(json['max_accuracy']),
      message: asText(json['message']),
    );
  }
}

class FormQuestionModel {
  const FormQuestionModel({
    required this.id,
    required this.code,
    required this.type,
    required this.label,
    this.hint,
    this.unit,
    this.isRequired = false,
    this.options = const [],
    this.rules = const ValidationRules(),
    this.formula,
  });

  final int id;

  /// Identifiant stable, utilisé par les conditions et les formules.
  final String code;
  final QuestionType type;
  final String label;
  final String? hint;
  final String? unit;
  final bool isRequired;
  final List<QuestionOption> options;
  final ValidationRules rules;

  /// Formule des questions `calculated`, ex. `{poids} / pow({taille} / 100, 2)`.
  final String? formula;

  /// Bornes de l'échelle quand `rating_likert` n'a pas d'options explicites.
  int get ratingMin => (rules.min ?? 1).toInt();
  int get ratingMax => (rules.max ?? 5).toInt();

  String optionLabel(String value) => options
      .firstWhere(
        (o) => o.value == value,
        orElse: () => QuestionOption(value: value, label: value),
      )
      .label;

  factory FormQuestionModel.fromJson(Map<String, dynamic> json) {
    final id = requireInt(json['id'], 'question.id');
    final code = asText(json['code']) ?? 'q$id';
    final type = QuestionType.parse(json['type']);
    final options = [
      for (final option in sortByOrder(asMapList(json['options'])))
        QuestionOption.fromJson(option),
    ];
    final formula = asText(json['formula']);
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
      hint: asText(json['hint']),
      unit: asText(json['unit']),
      isRequired: asBool(json['is_required']),
      options: options,
      rules: ValidationRules.fromJson(asMap(json['validation_rules_json'])),
      formula: formula,
    );
  }
}

/// Tri stable sur le champ `order` (List.sort n'est pas stable en Dart).
List<Map<String, dynamic>> sortByOrder(List<Map<String, dynamic>> items) {
  final indexed = items.indexed.toList()
    ..sort((a, b) {
      final byOrder = (asInt(a.$2['order']) ?? a.$1).compareTo(
        asInt(b.$2['order']) ?? b.$1,
      );
      return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
    });
  return [for (final (_, item) in indexed) item];
}
