import 'dart:math' as math;

import '../models/form_question_model.dart';
import '../models/question_condition_model.dart';
import '../models/survey_schema.dart';
import 'expression_evaluator.dart';
import 'value_ops.dart';

/// État du formulaire pour un jeu de réponses donné.
class FormEvaluation {
  const FormEvaluation({
    required this.answers,
    required this.visibleQuestions,
    required this.requiredQuestions,
    required this.visibleSections,
  });

  /// Réponses pertinentes : questions visibles uniquement, calculs inclus.
  final Map<String, Object?> answers;
  final Set<String> visibleQuestions;
  final Set<String> requiredQuestions;

  /// Indices des sections ayant au moins une question visible.
  final List<int> visibleSections;
}

class ValidationIssue {
  const ValidationIssue({
    required this.questionCode,
    required this.sectionIndex,
    required this.message,
    required this.isMissing,
  });

  final String questionCode;
  final int sectionIndex;
  final String message;

  /// Vrai pour « réponse obligatoire absente », faux pour une valeur invalide.
  final bool isMissing;
}

/// Évalue conditions, calculs et validations. Aucun accès aux données : le même
/// code sert à la saisie, à la finalisation et aux tests.
///
/// Reproduit `app/Support/Forms/FormEngine.php`. Le serveur réévalue chaque
/// fiche reçue : un écart ferait refuser une saisie valide. Comme lui, on
/// parcourt le formulaire une seule fois, car la publication garantit que
/// chaque règle ne dépend que de questions précédentes.
class FormEngineService {
  final _expressions = <String, Expression>{};

  Expression _compile(String formula) =>
      _expressions[formula] ??= Expression.parse(formula);

  /// Vérifie les formules au téléchargement, pour ne pas découvrir une erreur
  /// de conception devant la personne enquêtée.
  void checkSchema(SurveySchema schema) {
    for (final question in schema.questions) {
      final formula = question.formula;
      if (question.type != QuestionType.calculated || formula == null) continue;
      for (final code in _compile(formula).references) {
        if (!schema.questionsByCode.containsKey(code)) {
          throw FormatException(
            'Formule de « ${question.code} » : question « $code » introuvable',
          );
        }
      }
    }
  }

  FormEvaluation evaluate(
    SurveySchema schema,
    Map<String, Object?> rawAnswers,
  ) {
    final visible = <String>{};
    final required = <String>{};
    final answers = <String, Object?>{};
    final scores = <String, double?>{};
    final visibleSections = <int>[];
    final jumps = _jumpsBySource(schema);
    var skipUntil = -1;
    var position = 0;

    bool allMatch(List<QuestionConditionModel> conditions) => conditions.every(
      (c) => conditionMatches(c.operator, answers[c.sourceCode], c.expected),
    );

    /// `null` si la question ne porte aucune règle pour cette action.
    bool? applies(FormQuestionModel question, ConditionAction action) {
      final groups = _groups(question, action);
      return groups.isEmpty ? null : groups.any(allMatch);
    }

    for (final (sectionIndex, section) in schema.sections.indexed) {
      final rule = section.visibility;
      bool holds(
        ({String code, ConditionOperator operator, String? expected}) c,
      ) => conditionMatches(c.operator, answers[c.code], c.expected);
      final sectionVisible =
          rule == null ||
          (rule.any
              ? rule.conditions.any(holds)
              : rule.conditions.every(holds));
      var hasVisible = false;

      for (final question in section.questions) {
        final code = question.code;
        if (sectionVisible &&
            position >= skipUntil &&
            applies(question, ConditionAction.show) != false &&
            applies(question, ConditionAction.hide) != true) {
          visible.add(code);
          hasVisible = true;
          final isCalculated = question.type == QuestionType.calculated;
          if (!isCalculated &&
              (question.isRequired ||
                  applies(question, ConditionAction.require) == true)) {
            required.add(code);
          }
          final result = isCalculated
              ? _compile(question.formula!).evaluate(scores)
              : null;
          final value = isCalculated
              ? (result == null ? null : plainNumber(result))
              : rawAnswers[code];
          if (isAnswered(value)) {
            answers[code] = value;
            scores[code] = score(question, value);
          }
        }
        for (final (target, conditions)
            in jumps[position] ??
                const <(int, List<QuestionConditionModel>)>[]) {
          if (allMatch(conditions)) skipUntil = math.max(skipUntil, target);
        }
        position++;
      }
      if (hasVisible) visibleSections.add(sectionIndex);
    }

    return FormEvaluation(
      answers: answers,
      visibleQuestions: visible,
      requiredQuestions: required,
      visibleSections: visibleSections,
    );
  }

  /// Valeur numérique d'une réponse : poids des options choisies, sinon le
  /// nombre lui-même.
  static double? score(FormQuestionModel question, Object? value) {
    if (question.options.isNotEmpty) {
      final selected = value is List ? value : [value];
      final weights = [
        for (final option in question.options)
          if (selected.contains(option.value)) ?option.weight,
      ];
      if (weights.isNotEmpty) return weights.reduce((a, b) => a + b);
    }
    return switch (value) {
      final bool v => v ? 1 : 0,
      final num v => v.toDouble(),
      final String v => parseNumeric(v),
      _ => null,
    };
  }

  /// Premier seuil d'alerte franchi, dans l'ordre défini par le formulaire.
  static QuestionAlert? alertFor(FormQuestionModel question, Object? value) {
    if (question.rules.alerts.isEmpty || !isAnswered(value)) return null;
    final number = score(question, value);
    if (number == null) return null;
    return question.rules.alerts.where((a) => a.matches(number)).firstOrNull;
  }

  static Iterable<List<QuestionConditionModel>> _groups(
    FormQuestionModel question,
    ConditionAction action,
  ) {
    final groups = <int, List<QuestionConditionModel>>{};
    for (final condition in question.conditions) {
      if (condition.action == action) {
        (groups[condition.group] ??= []).add(condition);
      }
    }
    return groups.values;
  }

  /// Sauts rangés par position de leur dernière question source : c'est là que
  /// toutes leurs conditions sont connues.
  static Map<int, List<(int, List<QuestionConditionModel>)>> _jumpsBySource(
    SurveySchema schema,
  ) {
    final positions = {
      for (final (index, q) in schema.questions.indexed) q.code: index,
    };
    final jumps = <int, List<(int, List<QuestionConditionModel>)>>{};
    for (final question in schema.questions) {
      for (final group in _groups(question, ConditionAction.jumpTo)) {
        final last = group
            .map((c) => positions[c.sourceCode]!)
            .reduce(math.max);
        (jumps[last] ??= []).add((positions[question.code]!, group));
      }
    }
    return jumps;
  }

  /// Problèmes des questions visibles, dans l'ordre du formulaire.
  List<ValidationIssue> validate(
    SurveySchema schema,
    FormEvaluation evaluation, {
    required DateTime referenceDate,
  }) {
    final today = isoDate(referenceDate);
    final issues = <ValidationIssue>[];
    for (final (sectionIndex, section) in schema.sections.indexed) {
      for (final question in section.questions) {
        if (!evaluation.visibleQuestions.contains(question.code)) continue;
        final value = evaluation.answers[question.code];
        final message = value != null
            ? _violation(question, value, today)
            : evaluation.requiredQuestions.contains(question.code)
            ? 'Réponse obligatoire'
            : null;
        if (message != null) {
          issues.add(
            ValidationIssue(
              questionCode: question.code,
              sectionIndex: sectionIndex,
              message: message,
              isMissing: value == null,
            ),
          );
        }
      }
    }
    return issues;
  }

  String? _violation(FormQuestionModel question, Object value, String today) {
    final rules = question.rules;
    switch (question.type) {
      case QuestionType.number || QuestionType.decimal:
        if (value is! num) return 'Nombre invalide';
        if (question.type == QuestionType.number && value is! int) {
          return 'Nombre entier attendu';
        }
        return _rangeViolation(rules, value);
      case QuestionType.calculated || QuestionType.ratingLikert:
        return value is num ? _rangeViolation(rules, value) : null;
      case QuestionType.shortText || QuestionType.longText:
        final text = '$value'.trim();
        final length = text.runes.length;
        if (rules.minLength case final min? when length < min) {
          return 'Au moins $min caractères';
        }
        if (rules.maxLength case final max? when length > max) {
          return 'Au plus $max caractères';
        }
        if (rules.pattern case final pattern? when !pattern.hasMatch(text)) {
          return 'Format invalide';
        }
        return null;
      case QuestionType.multipleChoice:
        final count = (value as List).length;
        if (rules.minSelections case final min? when count < min) {
          return 'Sélectionnez au moins $min réponse(s)';
        }
        if (rules.maxSelections case final max? when count > max) {
          return 'Sélectionnez au plus $max réponse(s)';
        }
        return null;
      case QuestionType.date:
        String bound(String raw) => raw == 'today' ? today : raw;
        if (rules.minDate case final min?
            when '$value'.compareTo(bound(min)) < 0) {
          return 'Date antérieure au ${frenchDate(bound(min))}';
        }
        if (rules.maxDate case final max?
            when '$value'.compareTo(bound(max)) > 0) {
          return 'Date postérieure au ${frenchDate(bound(max))}';
        }
        return null;
      case QuestionType.singleChoice ||
          QuestionType.dropdown ||
          QuestionType.time ||
          QuestionType.boolean ||
          QuestionType.gps ||
          QuestionType.photo:
        return null;
    }
  }

  static String? _rangeViolation(ValidationRules rules, num value) {
    final (min, max) = (rules.min, rules.max);
    if ((min == null || value >= min) && (max == null || value <= max)) {
      return null;
    }
    String show(double v) => '${plainNumber(v)}';
    if (min != null && max != null) {
      return 'La valeur doit être entre ${show(min)} et ${show(max)}';
    }
    return min != null ? 'Minimum : ${show(min)}' : 'Maximum : ${show(max!)}';
  }

  /// Date locale au format `YYYY-MM-DD`.
  static String isoDate(DateTime date) {
    final local = date.toLocal();
    String pad(int n) => '$n'.padLeft(2, '0');
    return '${local.year}-${pad(local.month)}-${pad(local.day)}';
  }

  static String frenchDate(String iso) {
    final parts = iso.split('-');
    return parts.length == 3 ? parts.reversed.join('/') : iso;
  }
}
