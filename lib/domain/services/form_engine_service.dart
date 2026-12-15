import '../models/form_question_model.dart';
import '../models/gps_point.dart';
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
class FormEngineService {
  final _expressions = <String, Expression>{};

  Expression _compile(String formula) =>
      _expressions[formula] ??= Expression.parse(formula);

  /// Vérifie les formules au téléchargement, pour ne pas découvrir une erreur
  /// de conception devant la personne enquêtée.
  void checkSchema(SurveySchema schema) {
    for (final question in schema.questions) {
      final formula = question.formula;
      if (formula == null) continue;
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
    Map<String, Object?> rawAnswers, {
    required DateTime referenceDate,
  }) {
    final questions = schema.questions;
    final indexByCode = {for (final (i, q) in questions.indexed) q.code: i};
    final sectionStart = <String, int>{};
    var offset = 0;
    for (final section in schema.sections) {
      sectionStart[section.code] = offset;
      offset += section.questions.length;
    }
    final jumps = <String, List<(QuestionConditionModel, int)>>{};
    final byQuestion = <String, List<QuestionConditionModel>>{};
    final bySection = <String, List<QuestionConditionModel>>{};
    for (final condition in schema.conditions) {
      final target = condition.targetQuestionCode;
      final section = condition.targetSectionCode;
      if (condition.action == ConditionAction.jumpTo) {
        final index = target == QuestionConditionModel.endOfForm
            ? questions.length
            : target != null
            ? indexByCode[target]!
            : sectionStart[section]!;
        (jumps[condition.sourceCode] ??= []).add((condition, index));
      } else if (target != null) {
        (byQuestion[target] ??= []).add(condition);
      } else {
        (bySection[section!] ??= []).add(condition);
      }
    }

    final values = <String, Object?>{
      for (final q in questions)
        if (q.type != QuestionType.calculated && isAnswered(rawAnswers[q.code]))
          q.code: rawAnswers[q.code],
    };
    final context = ExpressionContext(
      values: values,
      today: isoDate(referenceDate),
    );
    var visible = <String>{for (final q in questions) q.code};

    // Une passe suffit quand chaque règle dépend de questions précédentes ; les
    // suivantes traitent les références vers l'aval. La borne arrête un schéma
    // circulaire.
    for (var pass = 0; pass < 25; pass++) {
      var changed = false;
      final nextVisible = <String>{};
      var skipUntil = 0;
      var index = 0;
      for (final section in schema.sections) {
        final sectionVisible = _isShown(bySection[section.code], values);
        for (final question in section.questions) {
          final code = question.code;
          final shown =
              index >= skipUntil &&
              sectionVisible &&
              _isShown(byQuestion[code], values);
          Object? value;
          if (shown) {
            nextVisible.add(code);
            if (question.type == QuestionType.calculated) {
              final result = _compile(question.formula!).evaluate(context);
              value = result is num ? plainNumber(result) : result;
            } else {
              value = rawAnswers[code];
            }
            if (!isAnswered(value)) value = null;
          }
          if (values[code] != value) changed = true;
          if (value == null) {
            values.remove(code);
          } else {
            values[code] = value;
          }
          if (shown) {
            for (final (condition, target)
                in jumps[code] ?? const <(QuestionConditionModel, int)>[]) {
              if (target > index && matches(condition, value)) {
                skipUntil = target;
                break;
              }
            }
          }
          index++;
        }
      }
      if (nextVisible.length != visible.length ||
          !nextVisible.containsAll(visible)) {
        changed = true;
      }
      visible = nextVisible;
      if (!changed) break;
    }

    bool required(FormQuestionModel q) =>
        visible.contains(q.code) &&
        q.type != QuestionType.calculated &&
        (q.isRequired ||
            _holds(byQuestion[q.code], ConditionAction.require, values) ==
                true);

    return FormEvaluation(
      answers: values,
      visibleQuestions: visible,
      requiredQuestions: {
        for (final q in questions)
          if (required(q)) q.code,
      },
      visibleSections: [
        for (final (i, section) in schema.sections.indexed)
          if (section.questions.any((q) => visible.contains(q.code))) i,
      ],
    );
  }

  bool _isShown(
    List<QuestionConditionModel>? conditions,
    Map<String, Object?> values,
  ) =>
      _holds(conditions, ConditionAction.show, values) != false &&
      _holds(conditions, ConditionAction.hide, values) != true;

  /// Résultat combiné des règles [action] d'une cible, `null` s'il n'y en a pas.
  bool? _holds(
    List<QuestionConditionModel>? conditions,
    ConditionAction action,
    Map<String, Object?> values,
  ) {
    if (conditions == null) return null;
    final rules = conditions.where((c) => c.action == action);
    if (rules.isEmpty) return null;
    bool test(QuestionConditionModel c) => matches(c, values[c.sourceCode]);
    return rules.any((c) => c.matchAny) ? rules.any(test) : rules.every(test);
  }

  /// Une question sans réponse ne satisfait aucune règle, `not_equals` compris :
  /// rien n'apparaît avant que l'enquêteur ait répondu. Seul `is_answered` avec
  /// la valeur `false` teste l'absence de réponse.
  bool matches(QuestionConditionModel condition, Object? actual) {
    final expected = condition.value;
    if (condition.operator == ConditionOperator.isAnswered) {
      return isAnswered(actual) == (toBool(expected) ?? true);
    }
    if (!isAnswered(actual)) return false;
    return switch (condition.operator) {
      ConditionOperator.equals => looseEquals(actual, expected),
      ConditionOperator.notEquals => !looseEquals(actual, expected),
      ConditionOperator.greaterThan =>
        (looseCompare(actual, expected) ?? 0) > 0,
      ConditionOperator.lessThan => (looseCompare(actual, expected) ?? 0) < 0,
      ConditionOperator.isIn => toValueList(expected).any(
        (item) => actual is List
            ? actual.any((a) => looseEquals(a, item))
            : looseEquals(actual, item),
      ),
      ConditionOperator.contains =>
        actual is List
            ? actual.any((a) => looseEquals(a, expected))
            : '$actual'.toLowerCase().contains('$expected'.toLowerCase()),
      ConditionOperator.isAnswered => throw StateError('traité plus haut'),
    };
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
        String? message;
        if (value != null) {
          final violation = _violation(question, value, today);
          if (violation != null) message = question.rules.message ?? violation;
        } else if (evaluation.requiredQuestions.contains(question.code)) {
          message = 'Réponse obligatoire';
        }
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
      case QuestionType.calculated:
        return value is num ? _rangeViolation(rules, value) : null;
      case QuestionType.shortText || QuestionType.longText:
        final text = '$value'.trim();
        if (rules.minLength case final min? when text.length < min) {
          return 'Au moins $min caractères';
        }
        if (rules.maxLength case final max? when text.length > max) {
          return 'Au plus $max caractères';
        }
        if (rules.pattern case final pattern? when !pattern.hasMatch(text)) {
          return 'Format invalide';
        }
        return null;
      case QuestionType.multipleChoice:
        final count = (value as List).length;
        if (rules.minSelected case final min? when count < min) {
          return 'Sélectionnez au moins $min réponse(s)';
        }
        if (rules.maxSelected case final max? when count > max) {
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
      case QuestionType.gps:
        if (rules.maxAccuracy case final max?
            when value is GpsPoint && value.accuracy > max) {
          return 'Précision insuffisante '
              '(${value.accuracy.round()} m, maximum ${max.round()} m)';
        }
        return null;
      case QuestionType.singleChoice ||
          QuestionType.dropdown ||
          QuestionType.time ||
          QuestionType.boolean ||
          QuestionType.ratingLikert ||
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
