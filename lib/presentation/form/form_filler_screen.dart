import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app_services.dart';
import '../../core/errors/app_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/survey_response_model.dart';
import '../collection/baseline_summary.dart';
import '../collection/subject_form_sheet.dart';
import '../widgets/common.dart';
import 'form_filler_cubit.dart';
import 'widgets/question_card.dart';

/// Saisie ou consultation d'une fiche, section par section.
class FormFillerScreen extends StatelessWidget {
  const FormFillerScreen({required this.clientUuid, super.key});

  final String clientUuid;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        FormFillerCubit(context.read<AppServices>(), clientUuid),
    child: const _FormFillerView(),
  );
}

class _FormFillerView extends StatefulWidget {
  const _FormFillerView();

  @override
  State<_FormFillerView> createState() => _FormFillerViewState();
}

class _FormFillerViewState extends State<_FormFillerView> {
  late final FormFillerCubit _cubit = context.read();
  late final AppLifecycleListener _lifecycle;
  final _scroll = ScrollController();
  final _questionKeys = <String, GlobalKey>{};
  bool _isFinalizing = false;

  @override
  void initState() {
    super.initState();
    // Appel entrant, écran éteint, batterie vide : on écrit tout de suite.
    _lifecycle = AppLifecycleListener(
      onInactive: () => unawaited(_cubit.save()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _scrollToQuestion(String code) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _questionKeys[code]?.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.1,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  Future<void> _finalize() async {
    if (_isFinalizing) return;
    setState(() => _isFinalizing = true);
    try {
      final done = await _cubit.finalize();
      if (!mounted) return;
      if (done) {
        _showMessage('Fiche terminée et prête à l\'envoi.');
        _leave();
        return;
      }
      final count = _cubit.state?.issues.length ?? 0;
      _showMessage(
        count == 0
            ? 'La fiche n\'a pas pu être enregistrée. Vérifiez l\'espace libre '
                  'du téléphone.'
            : '$count réponse(s) à compléter ou à corriger.',
      );
    } on AppException catch (e) {
      if (mounted) _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _isFinalizing = false);
    }
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/');

  Future<void> _reopen() async {
    try {
      await _cubit.reopen();
    } on AppException catch (e) {
      if (mounted) _showMessage(e.message);
    }
  }

  Future<void> _showSections(FormFillerState state) async {
    final index = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (final (position, index) in state.visibleSections.indexed)
            ListTile(
              minTileHeight: 60,
              selected: index == state.sectionIndex,
              leading: CircleAvatar(child: Text('${position + 1}')),
              title: Text(state.schema.sections[index].title),
              subtitle: state.errorCount(index) == 0
                  ? null
                  : Text(
                      '${state.errorCount(index)} réponse(s) à revoir',
                      style: const TextStyle(color: AppColors.error),
                    ),
              onTap: () => Navigator.pop(context, index),
            ),
        ],
      ),
    );
    if (index != null) _cubit.goTo(index);
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<FormFillerCubit, FormFillerState?>(
        listenWhen: (before, after) =>
            before?.sectionIndex != after?.sectionIndex,
        listener: (_, _) {
          if (_scroll.hasClients) _scroll.jumpTo(0);
        },
      ),
      BlocListener<FormFillerCubit, FormFillerState?>(
        listenWhen: (before, after) =>
            after?.focusRequest != null &&
            before?.focusRequest != after?.focusRequest,
        listener: (_, state) =>
            _scrollToQuestion(state!.focusRequest!.questionCode),
      ),
    ],
    child: BlocBuilder<FormFillerCubit, FormFillerState?>(
      builder: (context, state) => state == null
          ? Scaffold(
              appBar: AppBar(),
              body: const Center(child: CircularProgressIndicator()),
            )
          : _buildForm(state),
    ),
  );

  Widget _buildForm(FormFillerState state) {
    final section = state.section;
    final questions = [
      for (final question in section.questions)
        if (state.evaluation.visibleQuestions.contains(question.code)) question,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(state.response.surveyTitle),
        actions: [if (state.isEditable) _SaveIndicator(state.saveState)],
      ),
      body: Column(
        children: [
          _SectionHeader(state: state, onTap: () => _showSections(state)),
          Expanded(
            child: SingleChildScrollView(
              // Une clé par section : les champs texte repartent de zéro.
              key: ValueKey((state.sectionIndex, state.isEditable)),
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  ..._notices(state),
                  if (section.description != null) Text(section.description!),
                  for (final question in questions)
                    KeyedSubtree(
                      key: _questionKeys[question.code] ??= GlobalKey(),
                      child: QuestionCard(
                        question: question,
                        value: state.evaluation.answers[question.code],
                        isRequired: state.evaluation.requiredQuestions.contains(
                          question.code,
                        ),
                        isEnabled: state.isEditable,
                        error: state.isEditable
                            ? state.errorOf(question.code)
                            : null,
                        onChanged: (value) => _cubit.setAnswer(question, value),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _NavigationBar(
        state: state,
        isFinalizing: _isFinalizing,
        onPrevious: _cubit.previous,
        onNext: _cubit.next,
        onFinish: state.isEditable ? _finalize : _leave,
      ),
    );
  }

  List<Widget> _notices(FormFillerState state) {
    final response = state.response;
    final subject = state.subject;
    return [
      if (response.errorMessage != null && response.status != SyncStatus.synced)
        NoticeBox(
          color: AppColors.error,
          icon: Icons.error_outline,
          message: response.errorMessage!,
        ),
      if (!state.isEditable)
        NoticeBox(
          icon: Icons.lock_outline,
          message: switch (response.status) {
            SyncStatus.readyToSync =>
              'Fiche prête à l\'envoi. La modifier la remet en brouillon.',
            SyncStatus.syncing => 'Fiche en cours d\'envoi.',
            _ => 'Fiche envoyée : consultation seule.',
          },
          action: response.status == SyncStatus.readyToSync
              ? OutlinedButton.icon(
                  onPressed: _reopen,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Modifier la fiche'),
                )
              : null,
        ),
      if (state.saveState == SaveState.failed)
        NoticeBox(
          color: AppColors.error,
          icon: Icons.sd_card_alert_outlined,
          message:
              'La dernière saisie n\'est pas enregistrée. Libérez de l\'espace '
              'sur le téléphone, puis réessayez.',
          action: OutlinedButton(
            onPressed: () => unawaited(_cubit.save()),
            child: const Text('Réessayer'),
          ),
        ),
      if (subject != null && state.isFirst)
        Card(
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            shape: const Border(),
            leading: const Icon(Icons.person_outline),
            title: Text(
              subject.displayLabel,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: subject.externalCode == null
                ? null
                : Text(subject.externalCode!),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [BaselineSummary(subject)],
          ),
        ),
      if (subject?.syncError != null)
        NoticeBox(
          color: AppColors.error,
          icon: Icons.person_off_outlined,
          message: '${subject!.displayLabel} : ${subject.syncError}',
          action: OutlinedButton(
            onPressed: () async {
              await showSubjectForm(
                context,
                context.read<AppServices>(),
                subject: subject,
              );
              await _cubit.refreshSubject();
            },
            child: const Text('Corriger l\'entité'),
          ),
        ),
    ];
  }
}

class _SaveIndicator extends StatelessWidget {
  const _SaveIndicator(this.saveState);

  final SaveState saveState;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (saveState) {
      SaveState.saved => (Icons.check, 'Enregistré'),
      SaveState.saving => (Icons.more_horiz, 'Enregistrement'),
      SaveState.failed => (Icons.warning_amber, 'Non enregistré'),
    };
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(
        children: [Icon(icon, size: 18), const SizedBox(width: 4), Text(label)],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.state, required this.onTap});

  final FormFillerState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = state.visibleSections.length;
    final current = state.position + 1;
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Section $current sur $total',
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        Text(
                          state.section.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.expand_more, semanticLabel: 'Sections'),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: total == 0 ? 0 : current / total,
              minHeight: 5,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationBar extends StatelessWidget {
  const _NavigationBar({
    required this.state,
    required this.isFinalizing,
    required this.onPrevious,
    required this.onNext,
    required this.onFinish,
  });

  final FormFillerState state;
  final bool isFinalizing;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: 12,
          children: [
            if (!state.isFirst)
              Expanded(
                child: OutlinedButton(
                  onPressed: onPrevious,
                  child: const Text('Précédent'),
                ),
              ),
            Expanded(
              child: state.isLast
                  ? FilledButton(
                      onPressed: isFinalizing ? null : onFinish,
                      child: Text(state.isEditable ? 'Terminer' : 'Fermer'),
                    )
                  : FilledButton(
                      onPressed: onNext,
                      child: const Text('Suivant'),
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}
