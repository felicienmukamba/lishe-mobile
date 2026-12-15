import 'dart:convert';

import '../../domain/models/form_question_model.dart';
import '../../domain/models/gps_point.dart';
import '../../domain/services/value_ops.dart';

/// Colonnes de `local_answers` correspondant à une réponse.
typedef EncodedAnswer = ({
  String? text,
  double? number,
  String? json,
  String? attachment,
});

/// Passage entre la valeur manipulée par le formulaire et ses colonnes SQL.
///
/// | type                              | valeur Dart    | colonne                |
/// |-----------------------------------|----------------|------------------------|
/// | textes, date, time, choix unique  | `String`       | `value_text`           |
/// | nombres, échelle sans options     | `num`          | `value_number`         |
/// | boolean                           | `bool`         | `value_number` (0 / 1) |
/// | multiple_choice                   | `List<String>` | `value_json`           |
/// | gps                               | `GpsPoint`     | `value_json`           |
/// | photo                             | chemin relatif | `attachment_local_path`|
/// | calculated                        | `num`/`String`/`bool` | selon la valeur |
abstract final class AnswerCodec {
  static EncodedAnswer encode(FormQuestionModel question, Object value) {
    if (question.type == QuestionType.photo) {
      return (text: null, number: null, json: null, attachment: '$value');
    }
    return switch (value) {
      final bool v => (
        text: null,
        number: v ? 1 : 0,
        json: null,
        attachment: null,
      ),
      final num v => (
        text: null,
        number: v.toDouble(),
        json: null,
        attachment: null,
      ),
      final GpsPoint v => (
        text: null,
        number: null,
        json: jsonEncode(v.toJson()),
        attachment: null,
      ),
      final List<String> v => (
        text: null,
        number: null,
        json: jsonEncode(v),
        attachment: null,
      ),
      // Inclut un nombre encore mal saisi : on garde la frappe telle quelle.
      _ => (text: '$value', number: null, json: null, attachment: null),
    };
  }

  static Object? decode(FormQuestionModel question, EncodedAnswer answer) {
    switch (question.type) {
      case QuestionType.photo:
        return answer.attachment;
      case QuestionType.boolean:
        return answer.number == null ? null : answer.number != 0;
      case QuestionType.gps:
        final json = answer.json;
        if (json == null) return null;
        return GpsPoint.fromJson(
          (jsonDecode(json) as Map).cast<String, dynamic>(),
        );
      case QuestionType.multipleChoice:
        final json = answer.json;
        if (json == null) return null;
        return (jsonDecode(json) as List).cast<String>();
      default:
        final number = answer.number;
        return number == null ? answer.text : plainNumber(number);
    }
  }
}
