import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../domain/models/subject_model.dart';

/// Création d'une entité hors ligne, ou correction d'une entité ([subject]) que
/// le serveur n'a pas encore acceptée. Renvoie l'entité enregistrée.
Future<SubjectModel?> showSubjectForm(
  BuildContext context,
  AppServices services, {
  SubjectModel? subject,
  int? zoneId,
  String initialName = '',
}) => showModalBottomSheet<SubjectModel>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _SubjectForm(services, subject, zoneId, initialName),
);

class _SubjectForm extends StatefulWidget {
  const _SubjectForm(this.services, this.subject, this.zoneId, this.name);

  final AppServices services;
  final SubjectModel? subject;
  final int? zoneId;
  final String name;

  @override
  State<_SubjectForm> createState() => _SubjectFormState();
}

class _SubjectFormState extends State<_SubjectForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.subject?.displayLabel ?? widget.name,
  );
  late final _code = TextEditingController(text: widget.subject?.externalCode);
  late String _type = widget.subject?.subjectType ?? SubjectType.household.wire;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final repository = widget.services.subjects;
    final existing = widget.subject;
    final SubjectModel? saved;
    if (existing == null) {
      saved = await repository.create(
        displayLabel: _name.text,
        subjectType: _type,
        externalCode: _code.text,
        zoneId: widget.zoneId,
      );
    } else {
      await repository.update(
        existing.localUuid,
        displayLabel: _name.text,
        subjectType: _type,
        externalCode: _code.text,
      );
      saved = await repository.find(existing.localUuid);
    }
    if (mounted) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.subject == null ? 'Nouvelle entité' : 'Corriger l\'entité',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Type'),
            items: [
              for (final wire in {
                for (final type in SubjectType.values) type.wire,
                _type,
              })
                DropdownMenuItem(
                  value: wire,
                  child: Text(SubjectType.labelOf(wire)),
                ),
            ],
            onChanged: (value) => _type = value ?? _type,
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('subject-name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nom'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Le nom est obligatoire'
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Code (facultatif)',
              helperText: 'Ex. numéro inscrit sur la carte du ménage',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    ),
  );
}
