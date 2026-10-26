import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class BreedComparisonRow extends StatelessWidget {
  const BreedComparisonRow({
    required this.label,
    required this.valA,
    required this.valB,
    required this.icon,
    required this.descriptorA,
    required this.descriptorB,
    super.key,
  });

  final String label;
  final int valA;
  final int valB;
  final IconData icon;
  final String descriptorA;
  final String descriptorB;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final iconColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;
    final labelColor = isDark ? AppColors.textDarkSecondary : Colors.grey[600];
    final scoreColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.textLightPrimary;

    final progressBgColor = isDark
        ? AppColors.surfaceDark.withValues(alpha: 0.5)
        : Colors.grey.withValues(alpha: 0.1);

    final valueColor = AppColors.primary.withValues(alpha: 0.8);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: labelColor,
                  ),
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
                    valueColor: AlwaysStoppedAnimation(valueColor),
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
                  valueColor: AlwaysStoppedAnimation(valueColor),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$valA/5 · $descriptorA',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: scoreColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$valB/5 · $descriptorB',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: scoreColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
