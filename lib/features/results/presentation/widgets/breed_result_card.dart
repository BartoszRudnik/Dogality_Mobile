import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/utils/localized_match_explanation.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class BreedResultCard extends StatelessWidget {
  const BreedResultCard({
    required this.match,
    required this.rank,
    super.key,
  });

  final MatchResult match;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final breed = match.breed;
    final isTopMatch = rank == 1;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    const borderColor = AppColors.primary;
    final titleColor = isDark ? AppColors.textDarkPrimary : AppColors.secondary;

    final tagBg = AppColors.primary.withValues(alpha: 0.15);
    final tagText = isDark ? AppColors.primary : const Color(0xFF009E91);

    const warningIcon = Colors.orange;
    final warningText = isDark ? Colors.orange[300] : Colors.orange[800];

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => BreedDetailsPage(
            breed: match.breed,
            matchPercentage: match.matchPercentage,
          ),
          settings: const RouteSettings(name: 'BreedDetailsPage'),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: isTopMatch ? Border.all(color: borderColor, width: 2) : null,
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                DogImage(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  imageUrl: breed.imageUrlEndpoint,
                  height: 200,
                  width: double.infinity,
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isTopMatch ? AppColors.primary : Colors.black87,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      context.l10n.resultsMatch(match.matchPercentage),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$rank. ${breed.name}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: match.matchReasons.map((reason) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tagBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          localizeMatchExplanation(context, reason),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: tagText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (match.warnings.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: warningIcon,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            localizeMatchExplanation(
                              context,
                              match.warnings.first,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: warningText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
