import 'form_question_model.dart';
import 'form_section_model.dart';
import 'json_utils.dart';
import 'question_condition_model.dart';

/// Formulaire complet et figé, tel que publié par le serveur
/// (`SurveyPublisherService::snapshot`). L'ordre des listes fait foi.
class SurveySchema {
  SurveySchema({required this.sections})
    : questions = [for (final s in sections) ...s.questions],
      questionsByCode = {
        for (final s in sections)
          for (final q in s.questions) q.code: q,
      };

  static const supportedFormat = 1;

  final List<FormSectionModel> sections;

  /// Toutes les questions, dans l'ordre du formulaire.
  final List<FormQuestionModel> questions;
  final Map<String, FormQuestionModel> questionsByCode;

  /// Lève une [FormatException] si le schéma est incohérent.
  factory SurveySchema.fromJson(Map<String, dynamic> json) {
    if ((asInt(json['schema_format']) ?? 1) > supportedFormat) {
      throw const FormatException(
        'ce formulaire demande une version plus récente de l\'application',
      );
    }
    final rawSections = asMapList(json['sections']);
    final codesById = <int, String>{};
    for (final section in rawSections) {
      for (final question in asMapList(section['questions'])) {
        final id = requireInt(question['id'], 'question.id');
        final code =
            asText(question['code']) ??
            (throw FormatException('Question $id sans code'));
        if (codesById.containsValue(code)) {
          throw FormatException('Code de question en double : $code');
        }
        codesById[id] = code;
      }
    }
    if (codesById.isEmpty) {
      throw const FormatException('Le formulaire ne contient aucune question');
    }
    return SurveySchema(
      sections: [
        for (final (index, section) in rawSections.indexed)
          FormSectionModel(
            title: asText(section['title']) ?? 'Section ${index + 1}',
            description: asText(section['description']),
            visibility: SectionVisibilityRule.fromJson(
              asMap(section['visibility_rule']),
            ),
            questions: [
              for (final question in asMapList(section['questions']))
                FormQuestionModel.fromJson(question, codesById),
            ],
          ),
      ],
    );
  }
}
