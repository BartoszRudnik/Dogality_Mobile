import 'package:dogality/features/family_quiz/domain/entities/family_quiz_conflict.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class FamilyQuizConflictTile extends StatelessWidget {
  const FamilyQuizConflictTile({
    required this.conflict,
    super.key,
  });

  final FamilyQuizConflict conflict;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark.withValues(alpha: 0.9) : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.orange.withValues(alpha: 0.25) : Colors.orange.shade200,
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
            child: Text(
              _buildConflictText(conflict),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _buildConflictText(FamilyQuizConflict conflict) {
    return '${conflict.title}: ${conflict.description}';
  }
}
