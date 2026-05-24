import 'package:auto_size_text/auto_size_text.dart';
import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class OptionButton extends StatelessWidget {
  const OptionButton({
    required this.option,
    required this.onTap,
    super.key,
  });

  final QuizOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final borderColor = isDark ? Colors.grey[700]! : const Color(0xFFE0E0E0);
    final textColor = isDark ? AppColors.textDarkPrimary : AppColors.secondary;
    const iconColor = AppColors.primary;
    final chevronColor = isDark ? Colors.grey[600] : Colors.grey[400];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.primary.withValues(alpha: 0.1),
        highlightColor: AppColors.primary.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(
              color: borderColor,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              if (option.icon != null) ...[
                Icon(option.icon, color: iconColor, size: 24),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: AutoSizeText(
                  option.label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                  maxLines: 2,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: chevronColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
