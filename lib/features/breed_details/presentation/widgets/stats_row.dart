import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class StatRow extends StatelessWidget {
  const StatRow({
    required this.label,
    required this.value,
    required this.icon,
    super.key,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final iconColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;
    final labelColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.textLightPrimary;

    final progressBgColor = isDark
        ? AppColors.surfaceDark.withValues(alpha: 0.5)
        : Colors.grey.withValues(alpha: 0.1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: labelColor,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / 5,
                backgroundColor: progressBgColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getColorForValue(value),
                ),
                minHeight: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForValue(int val) {
    if (val >= 4) return AppColors.primary;
    if (val == 3) return Colors.amber;

    return Colors.orangeAccent;
  }
}
