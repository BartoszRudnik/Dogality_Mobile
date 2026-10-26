import 'dart:math' as math;

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_details/presentation/widgets/generate_report_card.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi_message.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/utils/localized_match_explanation.dart';
import 'package:dogality/features/results/presentation/widgets/report_free_sample_card.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class ReportPreviewPage extends StatefulWidget {
  const ReportPreviewPage({
    required this.match,
    required this.userAnswers,
    super.key,
  });

  final MatchResult match;
  final Map<String, Object> userAnswers;

  @override
  State<ReportPreviewPage> createState() => _ReportPreviewPageState();
}

class _ReportPreviewPageState extends State<ReportPreviewPage> {
  final GlobalKey _sampleKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  bool _sampleViewLogged = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scheduleSampleVisibilityCheck);
    _scheduleSampleVisibilityCheck();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scheduleSampleVisibilityCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _sampleViewLogged) return;
      final sampleContext = _sampleKey.currentContext;
      final sampleBox = sampleContext?.findRenderObject();
      if (sampleBox is! RenderBox || !sampleBox.hasSize) return;
      final top = sampleBox.localToGlobal(Offset.zero).dy;
      final bottom = top + sampleBox.size.height;
      final screenHeight = MediaQuery.sizeOf(context).height;
      final visibleHeight = math.max(
        0,
        math.min(bottom, screenHeight) - math.max(top, 0),
      );
      if (visibleHeight < math.min(sampleBox.size.height * 0.5, 120)) return;
      _sampleViewLogged = true;
      sl<AnalyticsService>()
          .logReportSampleViewed(
            breedId: widget.match.breed.id,
            matchPercentage: widget.match.matchPercentage,
          )
          .ignore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final userAnswers = widget.userAnswers;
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
        title: Text(context.l10n.resultsOwnershipPlan),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: DogalityContent(
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            DogiMessage(
              mood: DogiMood.curious,
              screen: 'report_preview',
              contextName: 'match_explanation',
              message: context.l10n.dogiExplanation,
            ),
            const SizedBox(height: 16),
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
                    context.l10n.reportPreviewYourMatch(match.matchPercentage),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.reportPreviewCouldFit(match.breed.name),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.reportPreviewSignals,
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
                      context.l10n.reportPreviewWhyWorks,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...reasons.map(
                      (reason) => _PreviewPoint(
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                        text: localizeMatchExplanation(context, reason),
                      ),
                    ),
                  ],
                  if (warnings.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.reportPreviewWorthConsidering,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...warnings.map(
                      (warning) => _PreviewPoint(
                        icon: Icons.info_outline_rounded,
                        color: Colors.orange,
                        text: localizeMatchExplanation(context, warning),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            ReportFreeSampleCard(
              key: _sampleKey,
              match: match,
              userAnswers: userAnswers,
            ),
            const SizedBox(height: 20),
            Text(
              context.l10n.reportPreviewUnlockFullPlan,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _PreviewPoint(
              icon: Icons.health_and_safety_outlined,
              color: AppColors.primary,
              text: context.l10n.reportPreviewHealth,
            ),
            _PreviewPoint(
              icon: Icons.school_outlined,
              color: AppColors.primary,
              text: context.l10n.reportPreviewTraining,
            ),
            _PreviewPoint(
              icon: Icons.account_balance_wallet_outlined,
              color: AppColors.primary,
              text: context.l10n.reportPreviewCosts,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.bookmark_border_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.reportPreviewCreditExplanation,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GenerateReportCard(
              breed: match.breed,
              paywallSource: 'quiz_results_preview',
              reportTitle: context.l10n.reportPreviewFullPlanTitle(
                match.breed.name,
              ),
              reportDescription: context.l10n.reportPreviewFullPlanDescription(
                match.matchPercentage,
              ),
              ctaLabel: context.l10n.reportPreviewUnlockOptions,
              personalization: personalization,
            ),
            const SizedBox(height: 24),
          ],
        ),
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
