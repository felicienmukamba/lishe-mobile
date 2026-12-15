import 'form_question_model.dart';
import 'form_section_model.dart';
import 'json_utils.dart';
import 'question_condition_model.dart';

/// Formulaire complet et figé, issu de `schema_snapshot_json`.
class SurveySchema {
  SurveySchema({required this.sections, this.conditions = const []})
    : questions = [for (final s in sections) ...s.questions],
      questionsByCode = {
        for (final s in sections)
          for (final q in s.questions) q.code: q,
      };

  final List<FormSectionModel> sections;
  final List<QuestionConditionModel> conditions;

  /// Toutes les questions, dans l'ordre du formulaire.
  final List<FormQuestionModel> questions;
  final Map<String, FormQuestionModel> questionsByCode;

  /// Lève une [FormatException] si le schéma est incohérent.
  factory SurveySchema.fromJson(Map<String, dynamic> json) {
    final rawSections = sortByOrder(asMapList(json['sections']));
    final sections = [
      for (final (index, section) in rawSections.indexed)
        FormSectionModel.fromJson(section, index),
    ];
    final codes = <String>{};
    final codesById = <int, String>{};
    for (final section in sections) {
      for (final question in section.questions) {
        if (!codes.add(question.code)) {
          throw FormatException(
            'Code de question en double : ${question.code}',
          );
        }
        codesById[question.id] = question.code;
      }
    }
    if (codes.isEmpty) {
      throw const FormatException('Le formulaire ne contient aucune question');
    }
    final sectionCodes = {for (final s in sections) s.code};
    final sectionCodesById = {
      for (final s in sections)
        if (s.id != null) s.id!: s.code,
    };

    QuestionConditionModel parse(
      Map<String, dynamic> raw, {
      String? owner,
      String? ownerSection,
    }) => QuestionConditionModel.fromJson(
      raw,
      questionCodesById: codesById,
      sectionCodesById: sectionCodesById,
      ownerCode: owner,
      ownerSectionCode: ownerSection,
    );

    final conditions = [
      for (final raw in asMapList(json['question_conditions'])) parse(raw),
      for (final (index, section) in rawSections.indexed) ...[
        for (final raw in asMapList(section['conditions']))
          parse(raw, ownerSection: sections[index].code),
        for (final question in asMapList(section['questions']))
          for (final raw in asMapList(question['conditions']))
            parse(
              raw,
              owner:
                  asText(question['code']) ?? codesById[asInt(question['id'])],
            ),
      ],
    ];
    for (final condition in conditions) {
      final target = condition.targetQuestionCode;
      final section = condition.targetSectionCode;
      if (!codes.contains(condition.sourceCode) ||
          (target != null &&
              target != QuestionConditionModel.endOfForm &&
              !codes.contains(target)) ||
          (section != null && !sectionCodes.contains(section))) {
        throw FormatException(
          'Condition sur « ${condition.sourceCode} » : référence introuvable',
        );
      }
    }
    return SurveySchema(sections: sections, conditions: conditions);
  }
}
