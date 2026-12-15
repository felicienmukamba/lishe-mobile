import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app_services.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/response_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../domain/models/survey_model.dart';
import '../../domain/models/survey_response_model.dart';
import '../auth/auth_cubit.dart';
import '../sync_queue/sync_cubit.dart';
import '../widgets/common.dart';
import 'dashboard_cubit.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => DashboardCubit(context.read<AppServices>()),
    child: const _DashboardView(),
  );
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthCubit>();
    final unsynced = await context.read<DashboardCubit>().countUnsynced();
    if (!context.mounted) return;
    final confirmed = await confirm(
      context,
      title: 'Se déconnecter ?',
      message: unsynced == 0
          ? 'Toutes vos données sont synchronisées.'
          : 'Attention : $unsynced élément(s) ne sont pas encore synchronisés. '
                'Ils restent sur cet appareil et seront envoyés après votre '
                'prochaine connexion.',
      action: 'Se déconnecter',
      isDestructive: unsynced > 0,
    );
    if (confirmed) await auth.logout();
  }

  Future<void> _start(BuildContext context, SurveyModel survey) async {
    final uuid = await context.read<DashboardCubit>().startDirectly(survey);
    if (!context.mounted) return;
    context.go(uuid == null ? '/start/${survey.id}' : '/form/$uuid');
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthCubit>().state.session;
    final sync = context.watch<SyncCubit>().state;
    final state = context.watch<DashboardCubit>().state;
    final surveys = state.surveys;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session?.name ?? '',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
            Text(
              session?.roleLabel ?? '',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (sync.needsLogin) ...[
            NoticeBox(
              color: AppColors.error,
              icon: Icons.lock_clock_outlined,
              message:
                  'Session en ligne expirée. Vous pouvez continuer à '
                  'collecter ; reconnectez-vous pour envoyer.',
              action: OutlinedButton(
                onPressed: () => context.go('/login?renew'),
                child: const Text('Se reconnecter'),
              ),
            ),
            const SizedBox(height: 16),
          ],
          _StatsGrid(state.stats),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: sync.isBusy
                ? null
                : () => context.read<SyncCubit>().push(),
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(
              sync.activity == SyncDirection.push
                  ? 'Envoi en cours…'
                  : 'Synchroniser maintenant',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: sync.isBusy
                ? null
                : () => context.read<SyncCubit>().pull(),
            icon: const Icon(Icons.cloud_download_outlined),
            label: Text(
              sync.activity == SyncDirection.pull
                  ? 'Téléchargement…'
                  : 'Mettre à jour les enquêtes',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            session?.lastPullAt == null
                ? 'Enquêtes jamais téléchargées sur cet appareil'
                : 'Dernière mise à jour : '
                      '${formatDateTime(session!.lastPullAt!)}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          Text(
            'Enquêtes disponibles (${surveys?.length ?? 0})',
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (surveys != null && surveys.isEmpty)
            const EmptyMessage(
              icon: Icons.assignment_outlined,
              message:
                  'Aucune enquête sur cet appareil. Connectez-vous à un '
                  'réseau puis touchez « Mettre à jour les enquêtes ».',
            ),
          for (final survey in surveys ?? const <SurveyModel>[])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SurveyCard(
                survey: survey,
                onTap: () => _start(context, survey),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid(this.stats);

  final CollectionStats stats;

  @override
  Widget build(BuildContext context) {
    final photos = stats.pendingAttachments;
    return Column(
      children: [
        Row(
          children: [
            _StatTile(SyncStatus.draft, 'Brouillons', stats.drafts),
            const SizedBox(width: 10),
            _StatTile(SyncStatus.readyToSync, 'En attente', stats.pending),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _StatTile(SyncStatus.error, 'À corriger', stats.errors),
            const SizedBox(width: 10),
            _StatTile(SyncStatus.synced, 'Synchronisées', stats.synced),
          ],
        ),
        if (photos > 0) ...[
          const SizedBox(height: 10),
          NoticeBox(
            icon: Icons.photo_library_outlined,
            message: '$photos photo(s) en attente d\'envoi.',
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.status, this.label, this.count);

  final SyncStatus status;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = count == 0 ? AppColors.muted : status.color;
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/queue?status=${status.wire}'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const Spacer(),
                    Icon(status.icon, color: color),
                  ],
                ),
                Text(label, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SurveyCard extends StatelessWidget {
  const _SurveyCard({required this.survey, required this.onTap});

  final SurveyModel survey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final target = survey.targetSubmissions;
    final progress = target == null
        ? '${survey.collectedCount} fiche(s) sur cet appareil'
        : '${survey.collectedCount} fiche(s) sur un objectif de $target';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      survey.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (survey.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        survey.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '${survey.type.label}, version ${survey.versionNumber}',
                    ),
                    Text(progress),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.add_circle,
                color: AppColors.primary,
                size: 34,
                semanticLabel: 'Nouvelle fiche',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
