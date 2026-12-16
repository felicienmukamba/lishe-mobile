import 'form_question_model.dart';
import 'question_condition_model.dart';

class FormSectionModel {
  const FormSectionModel({
    required this.title,
    required this.questions,
    this.description,
    this.visibility,
  });

  final String title;
  final String? description;
  final SectionVisibilityRule? visibility;
  final List<FormQuestionModel> questions;
}
