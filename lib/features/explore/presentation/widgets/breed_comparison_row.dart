import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class BreedComparisonRow extends StatelessWidget {
  const BreedComparisonRow({
    required this.label,
    required this.valA,
    required this.valB,
    required this.icon,
    super.key,
  });

  final String label;
  final int valA;
  final int valB;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final iconColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;
    final labelColor = isDark
        ? AppColors.textDarkSecondary
        : Colors.grey[600];
    final scoreColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.textLightPrimary;

    final progressBgColor = isDark
        ? AppColors.surfaceDark.withValues(alpha: 0.5)
        : Colors.grey.withValues(alpha: 0.1);

    final inactiveBarColor = isDark ? Colors.grey[700] : Colors.grey[400];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: labelColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: LinearProgressIndicator(
                    value: valA / 5,
                    backgroundColor: progressBgColor,
                    valueColor: AlwaysStoppedAnimation(
                      valA > valB ? AppColors.primary : inactiveBarColor,
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: LinearProgressIndicator(
                  value: valB / 5,
                  backgroundColor: progressBgColor,
                  valueColor: AlwaysStoppedAnimation(
                    valB > valA ? AppColors.primary : inactiveBarColor,
                  ),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$valA/5',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: scoreColor,
                ),
              ),
              Text(
                '$valB/5',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: scoreColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
