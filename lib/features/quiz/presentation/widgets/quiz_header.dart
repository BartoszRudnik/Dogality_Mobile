import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class QuizHeader extends StatelessWidget {
  const QuizHeader({
    required this.progress,
    required this.currentIndex,
    required this.quizQuestionsLength,
    super.key,
  });

  final double progress;
  final int currentIndex;
  final int quizQuestionsLength;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final totalColor = isDark ? Colors.grey[600] : Colors.grey[400];
    final progressBgColor = isDark ? Colors.grey[800] : Colors.grey[200];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${currentIndex + 1}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$quizQuestionsLength',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: totalColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: progressBgColor,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
