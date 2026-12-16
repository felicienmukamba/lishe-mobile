import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app_services.dart';
import '../../core/errors/app_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local/app_database.dart';
import '../../data/sync/sync_service.dart';
import '../../domain/models/survey_response_model.dart';
import '../widgets/common.dart';
import 'sync_cubit.dart';

/// Toutes les fiches de l'appareil, des plus récentes aux plus anciennes.
/// L'état vaut `null` pendant le chargement.
class SyncQueueCubit extends Cubit<List<SurveyResponseModel>?> {
  SyncQueueCubit(this._services) : super(null) {
    _subscription = _services.responses.watchAll().listen(emit);
  }

  final AppServices _services;
  late final StreamSubscription<List<SurveyResponseModel>> _subscription;

  Future<void> delete(String clientUuid) =>
      _services.responses.delete(clientUuid);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

class SyncQueueScreen extends StatelessWidget {
  const SyncQueueScreen({this.initialFilter, super.key});

  final SyncStatus? initialFilter;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SyncQueueCubit(context.read<AppServices>()),
    child: _SyncQueueView(initialFilter),
  );
}

class _SyncQueueView extends StatefulWidget {
  const _SyncQueueView(this.initialFilter);

  final SyncStatus? initialFilter;

  @override
  State<_SyncQueueView> createState() => _SyncQueueViewState();
}

class _SyncQueueViewState extends State<_SyncQueueView> {
  late SyncStatus? _filter = widget.initialFilter;

  Future<void> _delete(SurveyResponseModel response) async {
    final cubit = context.read<SyncQueueCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirm(
      context,
      title: 'Supprimer cette fiche ?',
      message:
          '« ${response.surveyTitle} » n\'a pas été envoyée. Ses réponses et '
          'ses photos seront définitivement perdues.',
      action: 'Supprimer',
      isDestructive: true,
    );
    if (!confirmed) return;
    try {
      await cubit.delete(response.clientUuid);
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncCubit>().state;
    final all = context.watch<SyncQueueCubit>().state;
    final shown = [
      for (final response in all ?? const <SurveyResponseModel>[])
        if (_filter == null || response.status == _filter) response,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fiches et synchronisation'),
        actions: [
          IconButton(
            tooltip: 'Journal',
            icon: const Icon(Icons.history),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              showDragHandle: true,
              builder: (_) => _SyncLogSheet(context.read<AppServices>().db),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: Colors.white,
            child: SwitchListTile(
              title: const Text('Envoi automatique'),
              subtitle: const Text(
                'Au retour du réseau, si la batterie le permet',
              ),
              value: sync.autoSync,
              onChanged: context.read<SyncCubit>().setAutoSync,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 8,
              children: [
                for (final status in [null, ...SyncStatus.values])
                  ChoiceChip(
                    label: Text(_chipLabel(status, all ?? const [])),
                    selected: _filter == status,
                    onSelected: (_) => setState(() => _filter = status),
                  ),
              ],
            ),
          ),
          Expanded(
            child: all == null
                ? const Center(child: CircularProgressIndicator())
                : shown.isEmpty
                ? const Center(
                    child: EmptyMessage(
                      icon: Icons.inbox_outlined,
                      message: 'Aucune fiche ici.',
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) => _ResponseCard(
                      response: shown[index],
                      onTap: () =>
                          context.push('/form/${shown[index].clientUuid}'),
                      onDelete: () => _delete(shown[index]),
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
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
        ),
      ),
    );
  }

  static String _chipLabel(SyncStatus? status, List<SurveyResponseModel> all) {
    final count = status == null
        ? all.length
        : all.where((r) => r.status == status).length;
    return '${status?.label ?? 'Toutes'} ($count)';
  }
}

class _ResponseCard extends StatelessWidget {
  const _ResponseCard({
    required this.response,
    required this.onTap,
    required this.onDelete,
  });

  final SurveyResponseModel response;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDeletable =
        !response.isCorrection &&
        switch (response.status) {
          SyncStatus.draft ||
          SyncStatus.readyToSync ||
          SyncStatus.error => true,
          SyncStatus.syncing || SyncStatus.synced => false,
        };
    final photos = response.pendingAttachments;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusBadge(response.status),
                  const Spacer(),
                  if (isDeletable)
                    IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: onDelete,
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
              Text(
                response.subjectLabel ?? response.surveyTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (response.subjectLabel != null) Text(response.surveyTitle),
              const SizedBox(height: 4),
              Text(
                response.syncedAt == null
                    ? 'Collectée le ${formatDateTime(response.collectedAt)}'
                    : 'Envoyée le ${formatDateTime(response.syncedAt!)}',
                style: const TextStyle(color: AppColors.muted),
              ),
              if (photos > 0)
                Text(
                  '$photos photo(s) en attente d\'envoi',
                  style: const TextStyle(color: AppColors.syncing),
                ),
              if (response.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 12),
                  child: Text(
                    response.errorMessage!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncLogSheet extends StatefulWidget {
  const _SyncLogSheet(this.db);

  final AppDatabase db;

  @override
  State<_SyncLogSheet> createState() => _SyncLogSheetState();
}

class _SyncLogSheetState extends State<_SyncLogSheet> {
  late final _logs = widget.db.watchSyncLogs();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<SyncLogRow>>(
    stream: _logs,
    builder: (context, snapshot) {
      final logs = snapshot.data ?? const [];
      if (logs.isEmpty) {
        return const EmptyMessage(
          icon: Icons.history,
          message: 'Aucune synchronisation pour le moment.',
        );
      }
      return ListView.builder(
        shrinkWrap: true,
        itemCount: logs.length,
        itemBuilder: (_, index) {
          final log = logs[index];
          final (icon, color) = switch (log.status) {
            'success' => (Icons.check_circle_outline, AppColors.synced),
            'partial' => (Icons.warning_amber, AppColors.syncing),
            _ => (Icons.error_outline, AppColors.error),
          };
          final name = log.direction == 'pull' ? 'Téléchargement' : 'Envoi';
          return ListTile(
            leading: Icon(icon, color: color),
            title: Text('$name, ${formatDateTime(log.createdAt)}'),
            subtitle: log.details == null ? null : Text(log.details!),
          );
        },
      );
    },
  );
}
