import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/subject_model.dart';
import '../widgets/common.dart';

/// Rappel de la collecte précédente d'une entité suivie.
class BaselineSummary extends StatelessWidget {
  const BaselineSummary(this.previous, {super.key});

  final PreviousCollection? previous;

  @override
  Widget build(BuildContext context) {
    final previous = this.previous;
    if (previous == null) {
      return const Text(
        'Aucune collecte précédente connue pour cette entité.',
        style: TextStyle(color: AppColors.muted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Collecte précédente, ${formatDate(previous.collectedAt)}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        if (previous.items.isEmpty)
          const Text(
            'Les valeurs de cette collecte ne sont pas disponibles sur ce '
            'téléphone.',
            style: TextStyle(color: AppColors.muted),
          ),
        for (final (label, value) in previous.items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
