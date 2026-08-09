import 'package:dogality/features/breed_details/presentation/widgets/generate_report_card.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReportPreviewPage extends StatelessWidget {
  const ReportPreviewPage({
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
    final reasons = match.matchReasons.take(3).toList();
    final warnings = match.warnings.take(2).toList();
    final personalization = BreedReportPersonalization(
      userAnswers: userAnswers,
      matchPercentage: match.matchPercentage,
      matchReasons: match.matchReasons,
      warnings: match.warnings,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your decision plan'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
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
                  'YOUR ${match.matchPercentage}% MATCH',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${match.breed.name} could be a great fit',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your quiz highlighted the following signals. Use them as a starting point before making a commitment.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary,
                    height: 1.45,
                  ),
                ),
                if (reasons.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Why this match works',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...reasons.map(
                    (reason) => _PreviewPoint(
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.success,
                      text: reason,
                    ),
                  ),
                ],
                if (warnings.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Worth considering',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...warnings.map(
                    (warning) => _PreviewPoint(
                      icon: Icons.info_outline_rounded,
                      color: Colors.orange,
                      text: warning,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Unlock your full plan',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const _PreviewPoint(
            icon: Icons.health_and_safety_outlined,
            color: AppColors.primary,
            text: 'Health priorities and questions for your vet',
          ),
          const _PreviewPoint(
            icon: Icons.school_outlined,
            color: AppColors.primary,
            text: 'Training guidance for the first weeks at home',
          ),
          const _PreviewPoint(
            icon: Icons.account_balance_wallet_outlined,
            color: AppColors.primary,
            text: 'Monthly costs and a first-year ownership checklist',
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.bookmark_border_rounded, color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your matches are free. Choose a one-time credit pack only if you unlock this plan — no subscription. You can create an account later to keep it on every device.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GenerateReportCard(
            breed: match.breed,
            paywallSource: 'quiz_results_preview',
            reportTitle: 'Your full plan for ${match.breed.name}',
            reportDescription:
                'Unlock training, health, and first-year cost guidance tailored to your ${match.matchPercentage}% match.',
            ctaLabel: 'See unlock options',
            personalization: personalization,
            onGenerateTapped: () {
              context
                  .read<ResultsCubit>()
                  .logReportPreviewCtaTapped(
                    breedId: match.breed.id,
                    matchPercentage: match.matchPercentage,
                  )
                  .ignore();
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PreviewPoint extends StatelessWidget {
  const _PreviewPoint({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
