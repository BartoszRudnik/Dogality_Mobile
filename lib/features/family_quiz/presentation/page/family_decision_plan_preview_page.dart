import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/presentation/page/family_decision_addendum_page.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class FamilyDecisionPlanPreviewPage extends HookWidget {
  const FamilyDecisionPlanPreviewPage({
    required this.result,
    super.key,
  });

  final FamilyQuizResult result;

  @override
  Widget build(BuildContext context) {
    final topMatch = result.topMatch;

    useEffect(
      () {
        if (topMatch != null) {
          sl<AnalyticsService>()
              .logFamilyDecisionPlanPreviewViewed(
                breedId: topMatch.breedId,
                participantCount: result.participantCount,
              )
              .ignore();
        }
        return null;
      },
      [topMatch?.breedId, result.participantCount],
    );

    if (topMatch == null) {
      return Scaffold(
        body: DogalityContent(
          child: Center(child: Text(context.l10n.familyPlanNoMatch)),
        ),
      );
    }

    return FutureBuilder<Breed?>(
      future: sl<BreedsRepository>().getBreedById(topMatch.breedId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: DogalityContent(
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final breed = snapshot.data;
        if (breed == null) {
          return Scaffold(
            body: DogalityContent(
              child: Center(
                child: Text(context.l10n.familyPlanBreedUnavailable),
              ),
            ),
          );
        }

        return _FamilyDecisionPlanContent(
          result: result,
          breed: breed,
        );
      },
    );
  }
}

class _FamilyDecisionPlanContent extends StatelessWidget {
  const _FamilyDecisionPlanContent({
    required this.result,
    required this.breed,
  });

  final FamilyQuizResult result;
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final topMatch = result.topMatch!;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.familyPlanTitle),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: DogalityContent(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.familyPlanMatch(topMatch.matchPercentage),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.familyPlanBreedCouldWork(breed.name),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.familyPlanBuiltFrom(result.participantCount),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textLightSecondary,
                      height: 1.45,
                    ),
                  ),
                  if (topMatch.strengths.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      context.l10n.familyPlanWhyWorks,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...topMatch.strengths
                        .take(3)
                        .map(
                          (reason) => _FamilyPreviewPoint(
                            icon: Icons.check_circle_outline_rounded,
                            color: AppColors.success,
                            text: reason,
                          ),
                        ),
                  ],
                  if (result.conflicts.isNotEmpty ||
                      topMatch.warnings.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.familyPlanDiscuss,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...topMatch.warnings
                        .take(2)
                        .map(
                          (warning) => _FamilyPreviewPoint(
                            icon: Icons.info_outline_rounded,
                            color: Colors.orange,
                            text: warning,
                          ),
                        ),
                    ...result.conflicts
                        .take(2)
                        .map(
                          (conflict) => _FamilyPreviewPoint(
                            icon: Icons.groups_outlined,
                            color: Colors.orange,
                            text: conflict.description,
                          ),
                        ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.familyPlanUnlockTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _FamilyPreviewPoint(
              icon: Icons.balance_rounded,
              color: AppColors.primary,
              text: context.l10n.familyPlanBenefitDealBreakers,
            ),
            _FamilyPreviewPoint(
              icon: Icons.home_outlined,
              color: AppColors.primary,
              text: context.l10n.familyPlanBenefitRoutine,
            ),
            _FamilyPreviewPoint(
              icon: Icons.account_balance_wallet_outlined,
              color: AppColors.primary,
              text: context.l10n.familyPlanBenefitChecklist,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(context.l10n.familyPlanFreeMatches),
            ),
            const SizedBox(height: 16),
            _FamilyAddendumCta(
              breed: breed,
              sessionId: result.sessionId,
              result: result,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _FamilyAddendumCta extends StatelessWidget {
  const _FamilyAddendumCta({
    required this.breed,
    required this.sessionId,
    required this.result,
  });

  final Breed breed;
  final String sessionId;
  final FamilyQuizResult result;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => FamilyDecisionAddendumPage(
            sessionId: sessionId,
            result: result,
            breed: breed,
          ),
        ),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      icon: const Icon(Icons.groups_rounded),
      label: Text(context.l10n.familyPlanViewOptions),
    ),
  );
}

class _FamilyPreviewPoint extends StatelessWidget {
  const _FamilyPreviewPoint({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
