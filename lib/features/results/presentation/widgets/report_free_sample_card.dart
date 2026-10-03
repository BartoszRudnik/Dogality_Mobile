import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/utils/report_free_sample.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class ReportFreeSampleCard extends StatelessWidget {
  const ReportFreeSampleCard({
    required this.match,
    required this.userAnswers,
    super.key,
  });

  final MatchResult match;
  final Map<String, Object> userAnswers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final focus = reportSampleFocus(match, userAnswers);
    final trait = switch (focus) {
      ReportSampleFocus.activity => context.l10n.reportSampleTraitActivity,
      ReportSampleFocus.grooming => context.l10n.reportSampleTraitGrooming,
      ReportSampleFocus.noise => context.l10n.reportSampleTraitNoise,
      ReportSampleFocus.general => context.l10n.reportSampleTraitGeneral,
    };
    final rating = switch (focus) {
      ReportSampleFocus.activity => match.breed.specs.energyLevel,
      ReportSampleFocus.grooming => match.breed.specs.groomingNeeds,
      ReportSampleFocus.noise => match.breed.specs.barkingLevel,
      ReportSampleFocus.general => match.breed.specs.size,
    };
    final question = switch (focus) {
      ReportSampleFocus.activity => context.l10n.reportSampleQuestionActivity,
      ReportSampleFocus.grooming => context.l10n.reportSampleQuestionGrooming,
      ReportSampleFocus.noise => context.l10n.reportSampleQuestionNoise,
      ReportSampleFocus.general => context.l10n.reportSampleQuestionGeneral,
    };
    final firstWeekAction = switch (focus) {
      ReportSampleFocus.activity => context.l10n.reportSampleFirstWeekActivity,
      ReportSampleFocus.grooming => context.l10n.reportSampleFirstWeekGrooming,
      ReportSampleFocus.noise => context.l10n.reportSampleFirstWeekNoise,
      ReportSampleFocus.general => context.l10n.reportSampleFirstWeekGeneral,
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.reportSampleLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.reportSampleCatalogRating(
              match.breed.name,
              trait,
              rating,
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.reportSampleQuestionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(question, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text(
            context.l10n.reportSampleFirstWeekTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(firstWeekAction, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text(
            context.l10n.reportSampleCaveat,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textLightSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
