import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_breed_result_tile.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_conflict_tile.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/results/presentation/utils/localized_match_explanation.dart';
import 'package:dogality/features/results/presentation/widgets/match_score_explanation.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class FamilyQuizResultsBody extends HookWidget {
  const FamilyQuizResultsBody({
    required this.result,
    this.onViewDecisionPlan,
    super.key,
  });

  final FamilyQuizResult result;
  final VoidCallback? onViewDecisionPlan;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final breeds = useFuture(
      useMemoized(() => sl<BreedsRepository>().getBreeds(), [languageCode]),
      preserveState: false,
    );
    final questions = useFuture(
      useMemoized(() => loadLocalizedQuizQuestions(languageCode), [
        languageCode,
      ]),
      preserveState: false,
    );
    final breedNames = {
      for (final breed in breeds.data ?? const <Breed>[]) breed.id: breed.name,
    };
    final questionsById = {
      for (final question in questions.data ?? const <Map<String, dynamic>>[])
        question['id'] as String: question,
    };
    final conflictCount = result.conflicts.length;
    final visibleMatches = result.matches.take(5).toList(growable: false);

    useEffect(
      () {
        sl<AnalyticsService>()
            .logFamilyQuizResultsViewed(
              participantCount: result.participantCount,
              matchCount: visibleMatches.length,
            )
            .ignore();
        if (conflictCount > 0) {
          sl<AnalyticsService>()
              .logFamilyConflictViewed(conflictCount: conflictCount)
              .ignore();
        }
        return null;
      },
      [result.sessionId, conflictCount, visibleMatches.length],
    );

    if (breeds.connectionState != ConnectionState.done ||
        questions.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        if (visibleMatches.isEmpty) ...[
          const _NoFamilyMatchCard(),
          const SizedBox(height: 16),
        ],
        Text(
          context.l10n.familyQuizResultsSummary(
            result.participantCount,
            visibleMatches.length,
          ),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[500],
          ),
          textAlign: TextAlign.center,
        ),
        if (visibleMatches.isNotEmpty) ...[
          const SizedBox(height: 12),
          MatchScoreExplanation(
            hasTopScoreTie:
                visibleMatches.length > 1 &&
                visibleMatches[0].matchPercentage ==
                    visibleMatches[1].matchPercentage,
          ),
        ],
        if (result.participantCount > 1 &&
            result.topMatch != null &&
            onViewDecisionPlan != null) ...[
          const SizedBox(height: 16),
          _FamilyDecisionPlanCard(
            breedName:
                breedNames[result.topMatch!.breedId] ??
                result.topMatch!.breedName,
            matchPercentage: result.topMatch!.matchPercentage,
            participantCount: result.participantCount,
            onTap: () {
              sl<AnalyticsService>()
                  .logFamilyPlanTapped(
                    breedId: result.topMatch!.breedId,
                    source: 'family_quiz_results',
                  )
                  .ignore();
              onViewDecisionPlan!();
            },
          ),
        ],
        if (result.conflicts.isNotEmpty) ...[
          const SizedBox(height: 16),
          _FamilyQuizConflictsSummaryCard(
            conflictCount: conflictCount,
          ),
          const SizedBox(height: 16),
        ] else
          const SizedBox(height: 16),
        if (result.topMatch != null) ...[
          _TopMatchExplanation(
            match: result.topMatch!,
            breedName:
                breedNames[result.topMatch!.breedId] ??
                result.topMatch!.breedName,
          ),
          const SizedBox(height: 16),
        ],
        if (visibleMatches.length > 1) ...[
          Text(
            context.l10n.familyQuizOtherCompromises,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.familyQuizOtherCompromisesDescription,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 12),
        ],
        ...visibleMatches.asMap().entries.map(
          (entry) {
            final index = entry.key;
            final match = entry.value;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == visibleMatches.length - 1 ? 0 : 16,
              ),
              child:
                  FamilyQuizBreedResultCard(
                        match: match,
                        rank: index + 1,
                      )
                      .animate()
                      .fadeIn(
                        duration: 400.ms,
                        delay: (50 * index).ms,
                      )
                      .slideX(
                        begin: 0.2,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOutQuad,
                      ),
            );
          },
        ),
        if (result.conflicts.isNotEmpty) ...[
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.familyQuizConflictsTitle,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...result.conflicts.map(
                (conflict) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FamilyQuizConflictTile(
                    conflict: conflict,
                    question: questionsById[conflict.code],
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _NoFamilyMatchCard extends StatelessWidget {
  const _NoFamilyMatchCard();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.groups_outlined, color: AppColors.primary),
        const SizedBox(height: 10),
        Text(
          context.l10n.familyQuizNoSharedMatch,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.familyQuizNoSharedMatchDescription,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35),
        ),
      ],
    ),
  );
}

class _TopMatchExplanation extends StatelessWidget {
  const _TopMatchExplanation({required this.match, required this.breedName});

  final FamilyQuizBreedMatch match;
  final String breedName;

  @override
  Widget build(BuildContext context) {
    final reasons = match.strengths
        .take(3)
        .map((reason) => localizeMatchExplanation(context, reason))
        .join(' · ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.familyQuizWhyForEveryone,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reasons.isEmpty
                ? context.l10n.familyQuizStrongestNoReasons(breedName)
                : context.l10n.familyQuizStrongestWithReasons(
                    reasons,
                    breedName,
                  ),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _FamilyDecisionPlanCard extends StatelessWidget {
  const _FamilyDecisionPlanCard({
    required this.breedName,
    required this.matchPercentage,
    required this.participantCount,
    required this.onTap,
  });

  final String breedName;
  final int matchPercentage;
  final int participantCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF103331)
            : AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.familyQuizSharedPlan,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.familyQuizSharedPlanDescription(
                    breedName,
                    matchPercentage,
                    participantCount,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      context.l10n.familyQuizPreviewPlan,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FamilyQuizConflictsSummaryCard extends StatelessWidget {
  const _FamilyQuizConflictsSummaryCard({
    required this.conflictCount,
  });

  final int conflictCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBg = isDark ? const Color(0xFF2A1F0E) : const Color(0xFFFFF6EB);
    final borderColor = isDark
        ? const Color(0xFF5C3D1A)
        : const Color(0xFFF5D4A8);
    final iconBg = isDark ? const Color(0xFF3D2A10) : const Color(0xFFFFE8CB);
    final subtitleColor = isDark
        ? const Color(0xFFBBAA99)
        : Colors.grey.shade700;
    const iconColor = Color(0xFFF08A00);

    final title = context.l10n.familyQuizConflictSummaryTitle(conflictCount);
    final subtitle = context.l10n.familyQuizConflictSummaryDescription(
      conflictCount,
    );

    return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.people_alt_rounded,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: subtitleColor,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 350.ms)
        .slideY(begin: -0.08, end: 0, duration: 350.ms);
  }
}
