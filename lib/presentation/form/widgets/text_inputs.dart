import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../domain/models/form_question_model.dart';
import '../../../domain/services/form_engine_service.dart';
import 'choice_inputs.dart';

/// Textes et nombres.
class TextAnswerInput extends StatefulWidget {
  const TextAnswerInput({
    required this.question,
    required this.initialValue,
    required this.isEnabled,
    required this.onChanged,
    super.key,
  });

  final FormQuestionModel question;
  final Object? initialValue;
  final bool isEnabled;
  final ValueChanged<Object?> onChanged;

  /// Nombre si la saisie en est un, sinon le texte brut, que la validation
  /// signalera : une frappe n'est jamais ignorée en silence.
  static Object? parse(QuestionType type, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    if (!type.isNumeric) return text;
    final normalized = trimmed
        .replaceAll(',', '.')
        .replaceFirst(RegExp(r'\.$'), '');
    return num.tryParse(normalized) ?? trimmed;
  }

  @override
  State<TextAnswerInput> createState() => _TextAnswerInputState();
}

class _TextAnswerInputState extends State<TextAnswerInput> {
  late final _controller = TextEditingController(
    text: switch (widget.initialValue) {
      null => '',
      final num v => '$v'.replaceAll('.', ','),
      final value => '$value',
    },
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.question.type;
    final isLong = type == QuestionType.longText;
    return TextField(
      key: Key('input-${widget.question.code}'),
      controller: _controller,
      readOnly: !widget.isEnabled,
      minLines: isLong ? 3 : 1,
      maxLines: isLong ? 8 : 1,
      style: TextStyle(fontSize: type.isNumeric ? 20 : 17),
      textCapitalization: TextCapitalization.sentences,
      textInputAction: isLong ? TextInputAction.newline : TextInputAction.next,
      keyboardType: type.isNumeric
          ? TextInputType.numberWithOptions(
              decimal: type == QuestionType.decimal,
              signed: (widget.question.rules.min ?? -1) < 0,
            )
          : isLong
          ? TextInputType.multiline
          : TextInputType.text,
      inputFormatters: [
        if (type == QuestionType.number)
          FilteringTextInputFormatter.allow(RegExp('[0-9-]')),
        if (type == QuestionType.decimal)
          FilteringTextInputFormatter.allow(RegExp('[0-9.,-]')),
      ],
      decoration: InputDecoration(suffixText: widget.question.unit),
      onChanged: (text) => widget.onChanged(TextAnswerInput.parse(type, text)),
    );
  }
}

/// Champ qui ouvre un sélecteur, avec effacement si la réponse est facultative.
class PickerField extends StatelessWidget {
  const PickerField({
    required this.text,
    required this.placeholder,
    required this.icon,
    required this.onTap,
    this.onClear,
    super.key,
  });

  final String? text;
  final String placeholder;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: text == null,
        decoration: InputDecoration(
          hintText: placeholder,
          prefixIcon: Icon(icon),
          suffixIcon: text != null && onClear != null
              ? IconButton(
                  tooltip: 'Effacer',
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                )
              : const Icon(Icons.arrow_drop_down),
        ),
        child: text == null
            ? null
            : Text(text!, style: const TextStyle(fontSize: 17)),
      ),
    ),
  );
}

class DateInput extends StatelessWidget {
  const DateInput({
    required this.rules,
    required this.value,
    required this.isRequired,
    required this.onChanged,
    super.key,
  });

  final ValidationRules rules;
  final String? value;
  final bool isRequired;
  final ValueChanged<Object?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    DateTime? bound(String? raw) =>
        raw == 'today' ? now : DateTime.tryParse(raw ?? '');
    final first = bound(rules.minDate) ?? DateTime(1900);
    var last = bound(rules.maxDate) ?? DateTime(now.year + 10, 12, 31);
    if (last.isBefore(first)) last = first;
    var initial = DateTime.tryParse(value ?? '') ?? now;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDate: initial,
    );
    if (picked != null) onChanged(FormEngineService.isoDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(value ?? '');
    return PickerField(
      text: date == null
          ? null
          : DateFormat('EEEE d MMMM yyyy', 'fr').format(date),
      placeholder: 'Choisir une date',
      icon: Icons.calendar_today_outlined,
      onTap: () => _pick(context),
      onClear: isRequired ? null : () => onChanged(null),
    );
  }
}

class TimeInput extends StatelessWidget {
  const TimeInput({
    required this.value,
    required this.isRequired,
    required this.onChanged,
    super.key,
  });

  final String? value;
  final bool isRequired;
  final ValueChanged<Object?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final parts = value?.split(':').map(int.tryParse).toList();
    final current = parts != null && parts.length == 2 && !parts.contains(null)
        ? TimeOfDay(hour: parts[0]!, minute: parts[1]!)
        : TimeOfDay.now();
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;
    String pad(int n) => '$n'.padLeft(2, '0');
    onChanged('${pad(picked.hour)}:${pad(picked.minute)}');
  }

  @override
  Widget build(BuildContext context) => PickerField(
    text: value,
    placeholder: 'Choisir une heure',
    icon: Icons.schedule,
    onTap: () => _pick(context),
    onClear: isRequired ? null : () => onChanged(null),
  );
}

/// Liste déroulante en plein écran, avec recherche pour les longues listes.
class DropdownInput extends StatelessWidget {
  const DropdownInput({
    required this.question,
    required this.value,
    required this.isRequired,
    required this.onChanged,
    super.key,
  });

  final FormQuestionModel question;
  final String? value;
  final bool isRequired;
  final ValueChanged<Object?> onChanged;

  @override
  Widget build(BuildContext context) => PickerField(
    text: value == null ? null : question.optionLabel(value!),
    placeholder: 'Choisir dans la liste',
    icon: Icons.list,
    onTap: () async {
      final picked = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => OptionSheet(question: question, value: value),
      );
      if (picked != null) onChanged(picked);
    },
    onClear: isRequired ? null : () => onChanged(null),
  );
}
