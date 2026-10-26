import 'dart:async';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/explore/presentation/page/breed_comparison_page.dart';
import 'package:dogality/features/family_quiz/presentation/page/family_quiz_page.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi_match_explanation.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi_message.dart';
import 'package:dogality/features/quiz/presentation/page/scanning_rade_page.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/results/presentation/page/report_preview_page.dart';
import 'package:dogality/features/results/presentation/widgets/breed_result_card.dart';
import 'package:dogality/features/results/presentation/widgets/match_score_explanation.dart';
import 'package:dogality/features/results/presentation/widgets/report_preview_card.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    this.userAnswers = const {},
    this.minimumLoadingDuration = Duration.zero,
    super.key,
  });

  final Map<String, Object> userAnswers;
  final Duration minimumLoadingDuration;

  static const _topMatchComparisonThreshold = 7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.resultsTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: DogalityContent(
        child: BlocConsumer<ResultsCubit, ResultsState>(
          listenWhen: (previous, current) =>
              previous is! ResultsLoaded && current is ResultsLoaded,
          listener: (context, state) {
            if (state is ResultsLoaded && state.matches.isNotEmpty) {
              final topMatch = state.matches.first;
              if (topMatch.matchPercentage >= 90) {
                HapticFeedback.lightImpact().ignore();
              }
              context
                  .read<ResultsCubit>()
                  .logResultsViewed(
                    breedId: topMatch.breed.id,
                    matchPercentage: topMatch.matchPercentage,
                  )
                  .ignore();
            }
          },
          builder: (context, state) {
            if (state is ResultsInitial || state is ResultsLoading) {
              return ScanningRadarPage(
                preferences: [
                  if (userAnswers['living_space'] == 1)
                    context.l10n.exploreQuickApartment,
                  if (userAnswers['activity_level'] == 5)
                    context.l10n.exploreTraitHighEnergy,
                  if (userAnswers['grooming'] == 1)
                    context.l10n.exploreQuickLowGrooming,
                ],
              );
            } else if (state is ResultsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SingleChildScrollView(
                    child: DogiMessage(
                      mood: DogiMood.confused,
                      screen: 'results',
                      contextName: 'recoverable_error',
                      message: localizedErrorMessage(context, state.message),
                      actionLabel: context.l10n.tryAgain,
                      onTap: () => context
                          .read<ResultsCubit>()
                          .calculateResults(
                            userAnswers,
                            minimumLoadingDuration: minimumLoadingDuration,
                          )
                          .ignore(),
                    ),
                  ),
                ),
              );
            } else if (state is ResultsLoaded) {
              if (state.matches.isEmpty) {
                return Center(child: Text(context.l10n.resultsNoMatches));
              }

              final topMatch = state.matches.first;
              final secondMatch = state.matches.length > 1
                  ? state.matches[1]
                  : null;
              final shouldPromoteTopMatchComparison =
                  secondMatch != null &&
                  topMatch.matchPercentage - secondMatch.matchPercentage <=
                      _topMatchComparisonThreshold;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  BreedResultCard(match: topMatch, rank: 1)
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideX(
                        begin: 0.2,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOutQuad,
                      ),
                  const SizedBox(height: 12),
                  DogiMessage(
                    mood: DogiMood.forMatch(topMatch.matchPercentage),
                    screen: 'results',
                    contextName: 'match_reveal',
                    message: topMatch.matchPercentage >= 90
                        ? context.l10n.dogiMatchFound
                        : topMatch.matchPercentage >= 75
                        ? context.l10n.dogiMatchPositive
                        : context.l10n.dogiMatchCautious,
                    actionLabel: context.l10n.dogiSeeWhy,
                    onTap: () {
                      sl<AnalyticsService>()
                          .logMascotJourney(
                            event: 'match_explanation_opened',
                            source: 'solo_results',
                          )
                          .ignore();
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        routeSettings: const RouteSettings(
                          name: 'MatchExplanation',
                        ),
                        builder: (_) => DogiMatchExplanation(match: topMatch),
                      ).ignore();
                    },
                  ),
                  const SizedBox(height: 12),
                  MatchScoreExplanation(
                    hasTopScoreTie:
                        secondMatch?.matchPercentage ==
                        topMatch.matchPercentage,
                  ),
                  const SizedBox(height: 10),
                  const _TopMatchPlanConnector(),
                  const SizedBox(height: 10),
                  ReportPreviewCard(
                        match: topMatch,
                        onTap: () {
                          unawaited(
                            context.read<ResultsCubit>().logReportPreviewViewed(
                              breedId: topMatch.breed.id,
                              matchPercentage: topMatch.matchPercentage,
                            ),
                          );

                          Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => ReportPreviewPage(
                                match: topMatch,
                                userAnswers: state.userAnswers,
                              ),
                              settings: const RouteSettings(
                                name: 'ReportPreviewPage',
                              ),
                            ),
                          );
                        },
                      )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 50.ms)
                      .slideX(
                        begin: 0.2,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOutQuad,
                      ),
                  if (shouldPromoteTopMatchComparison) ...[
                    const SizedBox(height: 16),
                    _TopMatchesComparisonCard(
                          topMatch: topMatch,
                          secondMatch: secondMatch,
                          onTap: () {
                            unawaited(
                              context
                                  .read<ResultsCubit>()
                                  .logTopMatchesComparisonTapped(
                                    breedA: topMatch.breed.name,
                                    breedB: secondMatch.breed.name,
                                  ),
                            );
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => BreedComparisonPage(
                                  breedA: topMatch.breed,
                                  breedB: secondMatch.breed,
                                  analyticsSource: 'comparison_quiz_results',
                                ),
                                settings: const RouteSettings(
                                  name: 'TopMatchesComparisonPage',
                                ),
                              ),
                            );
                          },
                        )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 75.ms)
                        .slideX(
                          begin: 0.2,
                          end: 0,
                          duration: 400.ms,
                          curve: Curves.easeOutQuad,
                        ),
                  ],
                  for (
                    var index = 1;
                    index < state.matches.length;
                    index++
                  ) ...[
                    const SizedBox(height: 16),
                    BreedResultCard(
                          match: state.matches[index],
                          rank: index + 1,
                        )
                        .animate()
                        .fadeIn(
                          duration: 400.ms,
                          delay: (50 * (index + 1)).ms,
                        )
                        .slideX(
                          begin: 0.2,
                          end: 0,
                          duration: 400.ms,
                          curve: Curves.easeOutQuad,
                        ),
                  ],
                  const SizedBox(height: 24),
                  _FamilyQuizPromotionCard(
                        onTap: () {
                          unawaited(
                            context
                                .read<ResultsCubit>()
                                .logFamilyQuizPromotionTapped(),
                          );
                          Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const FamilyQuizPage(),
                              settings: const RouteSettings(
                                name: 'FamilyQuizPage',
                              ),
                            ),
                          );
                        },
                      )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 100.ms)
                      .slideX(
                        begin: 0.2,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOutQuad,
                      ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _FamilyQuizPromotionCard extends StatelessWidget {
  const _FamilyQuizPromotionCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceDark
            : AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.resultsFamilyTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.resultsFamilyDescription,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      context.l10n.resultsStartFamilyQuiz,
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

class _TopMatchesComparisonCard extends StatelessWidget {
  const _TopMatchesComparisonCard({
    required this.topMatch,
    required this.secondMatch,
    required this.onTap,
  });

  final MatchResult topMatch;
  final MatchResult secondMatch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceDark
            : AppColors.secondary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.25),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.compare_arrows_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.resultsCompareTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.resultsCompareDescription(
                    topMatch.breed.name,
                    topMatch.matchPercentage,
                    secondMatch.breed.name,
                    secondMatch.matchPercentage,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      context.l10n.resultsCompareTopMatches,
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

class _TopMatchPlanConnector extends StatelessWidget {
  const _TopMatchPlanConnector();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 4,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          context.l10n.resultsNextForTopMatch,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Divider(
            color: AppColors.primary,
            thickness: 1,
          ),
        ),
      ],
    );
  }
}
