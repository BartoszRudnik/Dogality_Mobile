import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class TagsWrap extends StatelessWidget {
  const TagsWrap({required this.breed, super.key});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final chipBgColor = isDark
        ? AppColors.surfaceDark
        : Colors.grey.withValues(alpha: 0.1);

    final textColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.secondary;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: breed.tags.map((tag) {
        return Chip(
          label: Text(tag.toUpperCase()),
          labelStyle: theme.textTheme.labelSmall?.copyWith(
            color: textColor,
            letterSpacing: 0.5,
          ),
          backgroundColor: chipBgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          side: BorderSide.none,
        );
      }).toList(),
    );
  }
}
