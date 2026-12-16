import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app_services.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/subject_repository.dart';
import '../../domain/models/subject_model.dart';
import '../widgets/common.dart';
import 'baseline_summary.dart';
import 'start_collection_cubit.dart';
import 'subject_form_sheet.dart';

class StartCollectionScreen extends StatelessWidget {
  const StartCollectionScreen({required this.surveyId, super.key});

  final int surveyId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        StartCollectionCubit(context.read<AppServices>(), surveyId),
    child: const _StartCollectionView(),
  );
}

class _StartCollectionView extends StatelessWidget {
  const _StartCollectionView();

  Future<void> _start(BuildContext context, [SubjectModel? subject]) async {
    final uuid = await context.read<StartCollectionCubit>().start(subject);
    if (context.mounted) context.go('/form/$uuid');
  }

  Future<void> _preview(BuildContext context, SubjectModel subject) async {
    final previous = await context.read<AppServices>().responses.previousOf(
      subject,
    );
    if (!context.mounted) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              subject.displayLabel,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(_describe(subject)),
            const SizedBox(height: 16),
            BaselineSummary(previous),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Commencer la fiche'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && context.mounted) await _start(context, subject);
  }

  Future<void> _create(BuildContext context, StartCollectionState state) async {
    final subject = await showSubjectForm(
      context,
      context.read<AppServices>(),
      zoneId: state.zoneId,
      initialName: state.query,
      defaultType: state.survey?.subjectType,
    );
    if (subject != null && context.mounted) await _start(context, subject);
  }

  static String _describe(SubjectModel subject) => [
    SubjectType.labelOf(subject.subjectType),
    subject.externalCode,
    if (!subject.isSynced) 'créé sur cet appareil',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StartCollectionCubit>();
    final state = context.watch<StartCollectionCubit>().state;
    final survey = state.survey;
    if (survey == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: state.isLoading
              ? const CircularProgressIndicator()
              : const EmptyMessage(
                  icon: Icons.assignment_late_outlined,
                  message: 'Cette enquête n\'est plus disponible.',
                ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(survey.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (state.zones.isNotEmpty) ...[
            DropdownButtonFormField<int?>(
              initialValue: state.zoneId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Zone d\'intervention',
              ),
              items: [
                const DropdownMenuItem(child: Text('Toutes les zones')),
                for (final zone in state.zones)
                  DropdownMenuItem(value: zone.id, child: Text(zone.name)),
              ],
              onChanged: cubit.setZone,
            ),
            const SizedBox(height: 14),
          ],
          if (state.usesSubjects) ...[
            TextField(
              key: const Key('subject-search'),
              onChanged: cubit.setQuery,
              decoration: const InputDecoration(
                labelText: 'Rechercher par nom ou code',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 14),
            for (final subject in state.subjects)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    minTileHeight: 64,
                    title: Text(
                      subject.displayLabel,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(_describe(subject)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _preview(context, subject),
                  ),
                ),
              ),
            if (state.subjects.isEmpty)
              EmptyMessage(
                icon: Icons.person_search_outlined,
                message: state.query.isEmpty
                    ? 'Aucune entité dans cette zone.'
                    : 'Aucun résultat pour « ${state.query} ».',
              ),
            if (state.subjects.length == SubjectRepository.searchLimit)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Seuls les premiers résultats sont affichés : précisez la '
                  'recherche.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.isMissingZone)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    state.zones.isEmpty
                        ? 'Aucune zone ne vous est affectée. Mettez à jour les '
                              'enquêtes ou prévenez votre superviseur.'
                        : 'Choisissez une zone pour créer une fiche ou une '
                              'entité.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              if (state.usesSubjects)
                FilledButton.icon(
                  onPressed: state.isMissingZone
                      ? null
                      : () => _create(context, state),
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('Nouvelle entité'),
                ),
              if (state.usesSubjects && !state.requiresSubject)
                const SizedBox(height: 10),
              if (!state.requiresSubject)
                OutlinedButton(
                  onPressed: state.isMissingZone ? null : () => _start(context),
                  child: Text(
                    state.usesSubjects
                        ? 'Continuer sans entité'
                        : 'Commencer la fiche',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
