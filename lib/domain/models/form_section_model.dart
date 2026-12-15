import 'form_question_model.dart';
import 'json_utils.dart';

class FormSectionModel {
  const FormSectionModel({
    required this.code,
    required this.title,
    required this.questions,
    this.id,
    this.description,
  });

  final int? id;
  final String code;
  final String title;
  final String? description;
  final List<FormQuestionModel> questions;

  factory FormSectionModel.fromJson(Map<String, dynamic> json, int index) {
    final id = asInt(json['id']);
    return FormSectionModel(
      id: id,
      code: asText(json['code']) ?? 's${id ?? index + 1}',
      title: asText(json['title']) ?? 'Section ${index + 1}',
      description: asText(json['description']),
      questions: [
        for (final question in sortByOrder(asMapList(json['questions'])))
          FormQuestionModel.fromJson(question),
      ],
    );
  }
}
