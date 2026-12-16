import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/text_normalizer.dart';
import '../../../domain/models/form_question_model.dart';

/// Grande case tactile, marquée par une icône en plus de la couleur.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.isCentered = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool isCentered;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    button: true,
    child: Material(
      color: isSelected
          ? AppColors.primary.withValues(alpha: 0.1)
          : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.outline,
          width: isSelected ? 2 : 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTheme.touchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisAlignment: isCentered
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    color: isSelected ? AppColors.primary : AppColors.muted,
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class SingleChoiceInput extends StatelessWidget {
  const SingleChoiceInput({
    required this.options,
    required this.value,
    required this.isRequired,
    required this.onChanged,
    super.key,
  });

  final List<QuestionOption> options;
  final String? value;
  final bool isRequired;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final option in options)
        _ChoiceTile(
          label: option.label,
          isSelected: option.value == value,
          icon: option.value == value
              ? Icons.radio_button_checked
              : Icons.radio_button_unchecked,
          // Un second appui retire une réponse facultative.
          onTap: () => onChanged(
            option.value == value && !isRequired ? null : option.value,
          ),
        ),
    ],
  );
}

class MultipleChoiceInput extends StatelessWidget {
  const MultipleChoiceInput({
    required this.options,
    required this.values,
    required this.onChanged,
    super.key,
  });

  final List<QuestionOption> options;
  final List<String> values;
  final ValueChanged<Object?> onChanged;

  void _toggle(String value) {
    final selected = {...values};
    if (!selected.remove(value)) selected.add(value);
    // Toujours dans l'ordre du formulaire, quel que soit l'ordre des appuis.
    final ordered = [
      for (final option in options)
        if (selected.contains(option.value)) option.value,
    ];
    onChanged(ordered.isEmpty ? null : ordered);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final option in options)
        _ChoiceTile(
          label: option.label,
          isSelected: values.contains(option.value),
          icon: values.contains(option.value)
              ? Icons.check_box
              : Icons.check_box_outline_blank,
          onTap: () => _toggle(option.value),
        ),
    ],
  );
}

class BooleanInput extends StatelessWidget {
  const BooleanInput({required this.value, required this.onChanged, super.key});

  final bool? value;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      for (final (choice, label, icon) in const [
        (true, 'Oui', Icons.check),
        (false, 'Non', Icons.close),
      ])
        Expanded(
          child: _ChoiceTile(
            label: label,
            icon: icon,
            isCentered: true,
            isSelected: value == choice,
            onTap: () => onChanged(choice),
          ),
        ),
    ],
  );
}

class RatingInput extends StatelessWidget {
  const RatingInput({
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    this.minLabel,
    this.maxLabel,
    super.key,
  });

  final int min;
  final int max;
  final int? value;
  final String? minLabel;
  final String? maxLabel;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = min; i <= max; i++)
            SizedBox(
              width: AppTheme.touchTarget,
              child: _ChoiceTile(
                label: '$i',
                isCentered: true,
                isSelected: value == i,
                onTap: () => onChanged(i),
              ),
            ),
        ],
      ),
      if (minLabel != null || maxLabel != null)
        Text(
          [
            if (minLabel != null) '$min : $minLabel',
            if (maxLabel != null) '$max : $maxLabel',
          ].join('   '),
          style: const TextStyle(color: AppColors.muted),
        ),
    ],
  );
}

/// Options d'une question `dropdown`. Renvoie la valeur choisie.
class OptionSheet extends StatefulWidget {
  const OptionSheet({required this.question, required this.value, super.key});

  final FormQuestionModel question;
  final String? value;

  @override
  State<OptionSheet> createState() => _OptionSheetState();
}

class _OptionSheetState extends State<OptionSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = widget.question.options;
    final options = [
      for (final option in all)
        if (normalizeForSearch(option.label).contains(_query)) option,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (all.length > 8)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Rechercher',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (text) =>
                    setState(() => _query = normalizeForSearch(text)),
              ),
            ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = option.value == widget.value;
                return ListTile(
                  minTileHeight: AppTheme.touchTarget,
                  title: Text(option.label),
                  selected: isSelected,
                  trailing: isSelected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, option.value),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
