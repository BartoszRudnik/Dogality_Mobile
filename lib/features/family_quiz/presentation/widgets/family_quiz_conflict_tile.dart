import 'package:dogality/features/family_quiz/domain/entities/family_quiz_conflict.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class FamilyQuizConflictTile extends StatelessWidget {
  const FamilyQuizConflictTile({
    required this.conflict,
    this.question,
    super.key,
  });

  final FamilyQuizConflict conflict;
  final Map<String, dynamic>? question;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final options = <String, String>{
      for (final option in question?['options'] as List<dynamic>? ?? const [])
        if (option is Map && option['label'] is String)
          option['value'].toString(): option['label'] as String,
    };
    final translatedValues = conflict.valueCodes
        .map((code) => options[code])
        .whereType<String>()
        .toList(growable: false);
    final hasAllValues =
        translatedValues.isNotEmpty &&
        translatedValues.length == conflict.valueCodes.length;
    final choices = hasAllValues
        ? context.l10n.familyConflictChoices(translatedValues.join(' · '))
        : context.l10n.familyConflictChoicesUnavailable;
    final prompt = switch (conflict.code) {
      'budget' => context.l10n.familyConflictDiscussBudget,
      'hypoallergenic' => context.l10n.familyConflictDiscussAllergies,
      'kids' => context.l10n.familyConflictDiscussKids,
      'time_commitment' => context.l10n.familyConflictDiscussTime,
      _ => context.l10n.familyConflictDiscuss,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceDark.withValues(alpha: 0.9)
            : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.orange.withValues(alpha: 0.25)
              : Colors.orange.shade200,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.groups_rounded,
            color: isDark ? Colors.orange[200] : Colors.orange[800],
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question?['title'] as String? ??
                      context.l10n.familyQuizConflictsTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$choices $prompt',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.35,
                    color: theme.textTheme.bodyMedium?.color?.withValues(
                      alpha: 0.82,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
