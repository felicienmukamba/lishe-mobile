import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/survey_response_model.dart';

String formatDateTime(DateTime date) =>
    DateFormat("d MMM yyyy 'à' HH:mm", 'fr').format(date.toLocal());

String formatDate(DateTime date) =>
    DateFormat('d MMM yyyy', 'fr').format(date.toLocal());

extension SyncStatusStyle on SyncStatus {
  Color get color => switch (this) {
    SyncStatus.draft => AppColors.draft,
    SyncStatus.readyToSync => AppColors.ready,
    SyncStatus.syncing => AppColors.syncing,
    SyncStatus.synced => AppColors.synced,
    SyncStatus.error => AppColors.error,
  };

  IconData get icon => switch (this) {
    SyncStatus.draft => Icons.edit_outlined,
    SyncStatus.readyToSync => Icons.schedule_send_outlined,
    SyncStatus.syncing => Icons.sync,
    SyncStatus.synced => Icons.check_circle_outline,
    SyncStatus.error => Icons.error_outline,
  };
}

/// Couleur, icône et texte : le statut reste lisible sans distinguer les
/// couleurs.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: status.color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(status.icon, size: 16, color: status.color),
        const SizedBox(width: 5),
        Text(
          status.label,
          style: TextStyle(
            color: status.color,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

/// Encadré d'information, d'avertissement ou d'erreur.
class NoticeBox extends StatelessWidget {
  const NoticeBox({
    required this.message,
    this.color = AppColors.ready,
    this.icon = Icons.info_outline,
    this.action,
    super.key,
  });

  final String message;
  final Color color;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        if (action != null) ...[const SizedBox(height: 10), action!],
      ],
    ),
  );
}

class EmptyMessage extends StatelessWidget {
  const EmptyMessage({required this.icon, required this.message, super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 44, color: AppColors.muted),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, fontSize: 16),
        ),
      ],
    ),
  );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool isDestructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: isDestructive
                ? FilledButton.styleFrom(backgroundColor: AppColors.error)
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
