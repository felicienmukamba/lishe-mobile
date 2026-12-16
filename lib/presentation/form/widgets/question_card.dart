import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/form_question_model.dart';
import '../../../domain/models/gps_point.dart';
import '../../../domain/services/form_engine_service.dart';
import '../../../domain/services/value_ops.dart';
import 'choice_inputs.dart';
import 'media_inputs.dart';
import 'text_inputs.dart';

/// Une question : libellé, aide, champ adapté au type, erreur.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    required this.question,
    required this.value,
    required this.isRequired,
    required this.isEnabled,
    required this.onChanged,
    this.error,
    super.key,
  });

  final FormQuestionModel question;
  final Object? value;
  final bool isRequired;
  final bool isEnabled;
  final ValueChanged<Object?> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) => Card(
    shape: error == null
        ? null
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.error, width: 2),
          ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: question.label,
              children: [
                if (isRequired)
                  const TextSpan(
                    text: ' *',
                    semanticsLabel: ' obligatoire',
                    style: TextStyle(color: AppColors.error),
                  ),
              ],
            ),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          if (question.hint != null) ...[
            const SizedBox(height: 4),
            Text(
              question.hint!,
              style: const TextStyle(color: AppColors.muted, fontSize: 15),
            ),
          ],
          const SizedBox(height: 12),
          IgnorePointer(ignoring: !isEnabled, child: _input()),
          if (error == null)
            if (FormEngineService.alertFor(question, value) case final alert?)
              _AlertLine(alert),
          if (error != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 20,
                  color: AppColors.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    error!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
  );

  Widget _input() => switch (question.type) {
    QuestionType.shortText ||
    QuestionType.longText ||
    QuestionType.number ||
    QuestionType.decimal => TextAnswerInput(
      question: question,
      initialValue: value,
      isEnabled: isEnabled,
      onChanged: onChanged,
    ),
    QuestionType.singleChoice => SingleChoiceInput(
      options: question.options,
      value: value as String?,
      isRequired: isRequired,
      onChanged: onChanged,
    ),
    QuestionType.multipleChoice => MultipleChoiceInput(
      options: question.options,
      values: (value as List?)?.cast<String>() ?? const [],
      onChanged: onChanged,
    ),
    QuestionType.dropdown => DropdownInput(
      question: question,
      value: value as String?,
      isRequired: isRequired,
      onChanged: onChanged,
    ),
    QuestionType.boolean => BooleanInput(
      value: value as bool?,
      onChanged: onChanged,
    ),
    QuestionType.ratingLikert => RatingInput(
      min: question.ratingMin,
      max: question.ratingMax,
      minLabel: question.rules.scaleMinLabel,
      maxLabel: question.rules.scaleMaxLabel,
      value: (value as num?)?.toInt(),
      onChanged: onChanged,
    ),
    QuestionType.date => DateInput(
      rules: question.rules,
      value: value as String?,
      isRequired: isRequired,
      onChanged: onChanged,
    ),
    QuestionType.time => TimeInput(
      value: value as String?,
      isRequired: isRequired,
      onChanged: onChanged,
    ),
    QuestionType.gps => GpsInput(
      value: value as GpsPoint?,
      isEnabled: isEnabled,
      onChanged: onChanged,
    ),
    QuestionType.photo => PhotoInput(
      question: question,
      path: value as String?,
      isEnabled: isEnabled,
      onChanged: onChanged,
    ),
    QuestionType.calculated => _CalculatedValue(question, value),
  };
}

/// Seuil franchi, ex. « Malnutrition aiguë sévère ». N'empêche pas de continuer.
class _AlertLine extends StatelessWidget {
  const _AlertLine(this.alert);

  final QuestionAlert alert;

  @override
  Widget build(BuildContext context) {
    final color = alert.isCritical ? AppColors.error : AppColors.syncing;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            alert.isCritical ? Icons.warning : Icons.warning_amber,
            color: color,
            semanticLabel: alert.isCritical ? 'Alerte critique' : 'Alerte',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              alert.label,
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalculatedValue extends StatelessWidget {
  const _CalculatedValue(this.question, this.value);

  final FormQuestionModel question;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    final text = switch (value) {
      null => 'En attente des réponses nécessaires',
      final num v => [formatNumber(v), ?question.unit].join(' '),
      _ => '$value',
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: value == null
            ? const TextStyle(color: AppColors.muted)
            : const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
      ),
    );
  }
}
