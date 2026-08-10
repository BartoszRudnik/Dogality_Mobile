import 'dart:async';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/breed_report/presentation/page/breed_report_page.dart';
import 'package:dogality/features/explore/presentation/page/breed_comparison_page.dart';
import 'package:dogality/features/family_quiz/presentation/page/family_quiz_page.dart';
import 'package:dogality/features/quiz/presentation/page/quiz_page.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/presentation/widgets/quiz_session_details_match_tile.dart';
import 'package:dogality/features/quiz_session_history/presentation/widgets/quiz_session_details_winner_card.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/page/report_preview_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class QuizSessionDetailsScreen extends StatelessWidget {
  const QuizSessionDetailsScreen({required this.session, super.key});

  static const _topMatchComparisonThreshold = 7;

  final QuizSession session;

  @override
  Widget build(BuildContext context) {
    if (session.matches.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'This quiz result is no longer available.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final topMatch = session.matches.first;
    final secondMatch = session.matches.length > 1 ? session.matches[1] : null;
    final shouldPromoteComparison =
        secondMatch != null &&
        topMatch.percentage - secondMatch.percentage <=
            _topMatchComparisonThreshold;
    final otherMatches = session.matches.skip(1).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Quiz date ${DateFormat.yMMMd().format(session.completedAt)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 24),
                QuizSessionDetailsWinnerCard(match: topMatch),
                const SizedBox(height: 12),
                _TopMatchPlanConnector(breedName: topMatch.breed.name),
                const SizedBox(height: 12),
                _HistoryDecisionPlanCard(match: topMatch, session: session),
                if (shouldPromoteComparison) ...[
                  const SizedBox(height: 16),
                  _HistoryComparisonCard(
                    topMatch: topMatch,
                    secondMatch: secondMatch,
                    onTap: () => _openComparison(
                      context,
                      topMatch: topMatch,
                      secondMatch: secondMatch,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (otherMatches.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => QuizSessionDetailsMatchTile(
                  match: otherMatches[index],
                ),
                childCount: otherMatches.length,
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            child: _HistoryFamilyQuizCard(
              onTap: () => _openFamilyQuiz(context),
            ),
          ),
        ),
      ],
    );
  }

  void _openComparison(
    BuildContext context, {
    required QuizMatch topMatch,
    required QuizMatch secondMatch,
  }) {
    unawaited(
      sl<AnalyticsService>().logHistoryComparisonTapped(
        breedA: topMatch.breed.name,
        breedB: secondMatch.breed.name,
      ),
    );
    unawaited(
      sl<AnalyticsService>().logComparisonStarted(
        breedA: topMatch.breed.name,
        breedB: secondMatch.breed.name,
        source: 'quiz_history',
      ),
    );
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => BreedComparisonPage(
            breedA: topMatch.breed,
            breedB: secondMatch.breed,
            analyticsSource: 'comparison_quiz_history',
          ),
          settings: const RouteSettings(
            name: 'HistoryTopMatchesComparisonPage',
          ),
        ),
      ),
    );
  }

  void _openFamilyQuiz(BuildContext context) {
    unawaited(sl<AnalyticsService>().logHistoryFamilyQuizTapped());
    unawaited(
      sl<AnalyticsService>().logFamilyQuizPromotionTapped(
        source: 'quiz_history',
      ),
    );
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => const FamilyQuizPage(),
          settings: const RouteSettings(name: 'FamilyQuizPage'),
        ),
      ),
    );
  }
}

class _TopMatchPlanConnector extends StatelessWidget {
  const _TopMatchPlanConnector({required this.breedName});

  final String breedName;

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
          'NEXT FOR YOUR #1 MATCH · $breedName',
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(child: Divider()),
      ],
    );
  }
}

class _HistoryDecisionPlanCard extends StatelessWidget {
  const _HistoryDecisionPlanCard({
    required this.match,
    required this.session,
  });

  final QuizMatch match;
  final QuizSession session;

  @override
  Widget build(BuildContext context) {
    final personalization = session.hasPersonalization
        ? BreedReportPersonalization(
            userAnswers: session.userAnswers,
            matchPercentage: match.percentage,
            matchReasons: match.matchReasons,
            warnings: match.warnings,
          )
        : null;

    return BlocProvider(
      create: (_) => sl<BreedReportCubit>()
        ..checkBreedReportAvailability(
          match.breed.id,
          personalization,
        ).ignore(),
      child: BlocBuilder<BreedReportCubit, BreedReportState>(
        builder: (context, state) {
          final isAvailable = state is BreedReportAvailable;
          final isChecking =
              state is BreedReportInitial || state is BreedReportLoading;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final title = isAvailable
              ? 'Your decision plan is ready'
              : session.hasPersonalization
              ? 'Your decision plan for ${match.breed.name}'
              : 'Refresh your decision plan';
          final description = isAvailable
              ? 'Your saved plan for ${match.breed.name} is ready whenever you need it.'
              : session.hasPersonalization
              ? 'Review why ${match.breed.name} fits your quiz, then unlock tailored training, health and first-year cost guidance.'
              : 'This older result does not include the answers needed for a tailored plan. Take a fresh quiz to update your recommendation.';
          final actionLabel = isChecking
              ? 'Checking your plan…'
              : isAvailable
              ? 'View your unlocked plan'
              : session.hasPersonalization
              ? "Preview ${match.breed.name}'s plan"
              : 'Retake your quiz';

          return _ActionCard(
            icon: isAvailable
                ? Icons.check_circle_outline_rounded
                : Icons.auto_awesome_rounded,
            title: title,
            description: description,
            actionLabel: actionLabel,
            onTap: isChecking
                ? null
                : () => _openPlan(
                    context,
                    state: state,
                    personalization: personalization,
                  ),
            backgroundColor: isDark
                ? AppColors.surfaceDark
                : AppColors.surfaceLight,
            borderColor: isAvailable
                ? AppColors.success.withValues(alpha: 0.6)
                : AppColors.primary.withValues(alpha: 0.45),
          );
        },
      ),
    );
  }

  void _openPlan(
    BuildContext context, {
    required BreedReportState state,
    required BreedReportPersonalization? personalization,
  }) {
    if (state is BreedReportAvailable) {
      _logPlanTap('unlocked');
      _openUnlockedReport(context, state.report, personalization);
      return;
    }

    if (!session.hasPersonalization) {
      _logPlanTap('retake_quiz');
      unawaited(
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const QuizPage(),
            settings: const RouteSettings(name: 'QuizPage'),
          ),
        ),
      );
      return;
    }

    _logPlanTap('preview');
    unawaited(
      sl<AnalyticsService>().logReportPreviewViewed(
        breedId: match.breed.id,
        matchPercentage: match.percentage,
      ),
    );
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ReportPreviewPage(
            match: MatchResult(
              breed: match.breed,
              matchPercentage: match.percentage,
              matchReasons: match.matchReasons,
              warnings: match.warnings,
            ),
            userAnswers: session.userAnswers,
          ),
          settings: const RouteSettings(name: 'HistoryReportPreviewPage'),
        ),
      ),
    );
  }

  void _openUnlockedReport(
    BuildContext context,
    BreedReport report,
    BreedReportPersonalization? personalization,
  ) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => BreedReportPage(
            breed: match.breed,
            initialReport: report,
            initialReportSource: BreedReportSource.cache,
            personalization: personalization,
          ),
          settings: const RouteSettings(name: 'HistoryBreedReportPage'),
        ),
      ),
    );
  }

  void _logPlanTap(String action) {
    unawaited(
      sl<AnalyticsService>().logHistoryPlanTapped(
        breedId: match.breed.id,
        action: action,
      ),
    );
  }
}

class _HistoryComparisonCard extends StatelessWidget {
  const _HistoryComparisonCard({
    required this.topMatch,
    required this.secondMatch,
    required this.onTap,
  });

  final QuizMatch topMatch;
  final QuizMatch secondMatch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _ActionCard(
      icon: Icons.compare_arrows_rounded,
      title: 'Deciding between your top two?',
      description:
          '${topMatch.breed.name} (${topMatch.percentage}%) and ${secondMatch.breed.name} (${secondMatch.percentage}%) are close matches. See the lifestyle trade-offs side by side.',
      actionLabel: 'Compare your top matches',
      onTap: onTap,
      backgroundColor: isDark
          ? AppColors.surfaceDark
          : AppColors.secondary.withValues(alpha: 0.05),
      borderColor: AppColors.secondary.withValues(alpha: 0.25),
    );
  }
}

class _HistoryFamilyQuizCard extends StatelessWidget {
  const _HistoryFamilyQuizCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _ActionCard(
      icon: Icons.groups_rounded,
      title: 'Deciding with someone else?',
      description:
          'Invite your household to answer separately and find one shared match together.',
      actionLabel: 'Start a Family Quiz',
      onTap: onTap,
      backgroundColor: isDark
          ? AppColors.surfaceDark
          : AppColors.primary.withValues(alpha: 0.06),
      borderColor: AppColors.primary.withValues(alpha: 0.3),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onTap,
    required this.backgroundColor,
    required this.borderColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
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
                Icon(icon, color: AppColors.primary),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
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
                      actionLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: onTap == null ? Colors.grey : AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      onTap == null
                          ? Icons.more_horiz_rounded
                          : Icons.arrow_forward_rounded,
                      color: onTap == null ? Colors.grey : AppColors.primary,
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
