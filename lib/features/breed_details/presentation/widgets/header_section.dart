import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({
    required this.breed,
    required this.matchPercentage,
    super.key,
  });

  final Breed breed;
  final int matchPercentage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final descriptionColor = isDark
        ? AppColors.textDarkPrimary.withValues(alpha: 0.9)
        : AppColors.textLightPrimary.withValues(
            alpha: 0.8,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (matchPercentage > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  context.l10n.resultsMatch(matchPercentage),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          breed.description.isNotEmpty
              ? breed.description
              : context.l10n.breedDetailsDefaultDescription,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: descriptionColor,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
