import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_breed_result_tile.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_conflict_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        if (visibleMatches.isEmpty) ...[
          const _NoFamilyMatchCard(),
          const SizedBox(height: 16),
        ],
        Text(
          '${result.participantCount} family members · ${visibleMatches.length} strongest matches',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[500],
          ),
          textAlign: TextAlign.center,
        ),
        if (result.participantCount > 1 &&
            result.topMatch != null &&
            onViewDecisionPlan != null) ...[
          const SizedBox(height: 16),
          _FamilyDecisionPlanCard(
            breedName: result.topMatch!.breedName,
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
          _TopMatchExplanation(match: result.topMatch!),
          const SizedBox(height: 16),
        ],
        if (visibleMatches.length > 1) ...[
          Text(
            'Other good compromises',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Each option balances a different part of your family’s preferences.',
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
                'Family Preferences That Differ',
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
          'No shared match yet',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your household answers did not produce a reliable shared recommendation. Start a new session when you are ready to review the biggest trade-offs together.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35),
        ),
      ],
    ),
  );
}

class _TopMatchExplanation extends StatelessWidget {
  const _TopMatchExplanation({required this.match});

  final FamilyQuizBreedMatch match;

  @override
  Widget build(BuildContext context) {
    final reasons = match.strengths.take(3).join(' · ');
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
            'Why this works for everyone',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reasons.isEmpty
                ? '${match.breedName} is the strongest balance of your shared home needs and personal preferences.'
                : '$reasons. Together, these make ${match.breedName} your strongest shared fit.',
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
                        'Your shared decision plan',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '$breedName is your $matchPercentage% family match. See the trade-offs and first-year plan built for $participantCount people.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      'Preview family plan',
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

    final title = conflictCount == 1
        ? 'Your family differs on 1 preference'
        : 'Your family differs on $conflictCount preferences';
    final subtitle = conflictCount == 1
        ? 'Keep this in mind while reviewing the match list below. The full list of differences can be found at the bottom of the page.'
        : 'Keep these differences in mind while reviewing the match list below. The full list of differences can be found at the bottom of the page.';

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
