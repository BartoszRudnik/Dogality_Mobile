import 'dart:async';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/results/presentation/utils/localized_match_explanation.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class FamilyQuizBreedResultCard extends HookWidget {
  const FamilyQuizBreedResultCard({
    required this.match,
    required this.rank,
    super.key,
  });

  final FamilyQuizBreedMatch match;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isTopMatch = rank == 1;

    final cardBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final titleColor = isDark ? AppColors.textDarkPrimary : AppColors.secondary;
    final tagBg = AppColors.primary.withValues(alpha: 0.15);
    final tagText = isDark ? AppColors.primary : const Color(0xFF009E91);

    final breedFuture = useFuture(
      useMemoized(
        () => sl<BreedsRepository>().getBreedById(match.breedId),
        [match.breedId, languageCode],
      ),
    );

    if (breedFuture.connectionState == ConnectionState.waiting) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    final breed = breedFuture.data;
    if (breed == null) {
      return _UnavailableBreedResultCard(
        breedName: match.breedName,
        matchPercentage: match.matchPercentage,
      );
    }

    return InkWell(
      onTap: () {
        sl<AnalyticsService>()
            .logFamilyMatchOpened(breedId: match.breedId, rank: rank)
            .ignore();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => BreedDetailsPage(
              breed: breed,
              matchPercentage: match.matchPercentage,
            ),
            settings: const RouteSettings(name: 'BreedDetailsPage'),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: isTopMatch
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.06),
              blurRadius: 18,
              offset: const Offset(0, 10),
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
                  if (!isTopMatch) ...[
                    const SizedBox(height: 6),
                    Text(
                      match.warnings.isNotEmpty
                          ? context.l10n.familyQuizTradeOff(
                              localizeMatchExplanation(
                                context,
                                match.warnings.first,
                              ),
                            )
                          : context.l10n.familyQuizAlternativeDescription,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                        height: 1.3,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: match.strengths.take(3).map((reason) {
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
                    ...match.warnings
                        .take(2)
                        .map(
                          (warning) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Icon(
                                    Icons.info_rounded,
                                    size: 16,
                                    color: isDark
                                        ? Colors.orange[200]
                                        : Colors.orange[800],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    localizeMatchExplanation(context, warning),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? Colors.orange[200]
                                          : Colors.orange[800],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        context.l10n.familyQuizViewBreedDetails,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableBreedResultCard extends StatelessWidget {
  const _UnavailableBreedResultCard({
    required this.breedName,
    required this.matchPercentage,
  });

  final String breedName;
  final int matchPercentage;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      context.l10n.familyQuizUnavailableBreedDescription(
        breedName,
        matchPercentage,
      ),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35),
    ),
  );
}
