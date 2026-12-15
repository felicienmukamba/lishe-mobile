import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/subject_model.dart';
import '../widgets/common.dart';

/// Rappel de la collecte précédente d'une entité suivie.
class BaselineSummary extends StatelessWidget {
  const BaselineSummary(this.subject, {super.key});

  final SubjectModel subject;

  @override
  Widget build(BuildContext context) {
    final items = subject.baselineItems;
    if (items.isEmpty) {
      return const Text(
        'Aucune collecte précédente connue pour cette entité.',
        style: TextStyle(color: AppColors.muted),
      );
    }
    final date = subject.baselineCollectedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          date == null
              ? 'Collecte précédente'
              : 'Collecte précédente, ${formatDate(date)}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        for (final (label, value) in items)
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
