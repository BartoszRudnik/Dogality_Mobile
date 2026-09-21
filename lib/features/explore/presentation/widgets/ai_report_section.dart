import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/breed_report/presentation/page/paywall_page.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/explore/presentation/screen/comparison_report_screen.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AIReportSection extends StatelessWidget {
  const AIReportSection({
    required this.breedA,
    required this.breedB,
    this.analyticsSource = 'comparison_explore',
    super.key,
  });

  final Breed breedA;
  final Breed breedB;
  final String analyticsSource;

  @override
  Widget build(BuildContext context) {
    Future<void> openReport(
      BuildContext context,
      ComparisonCubit comparisonCubit,
      String markdownContent,
      String reportSource,
    ) async {
      await comparisonCubit.logReportViewed(
        breed1: breedA.name,
        breed2: breedB.name,
        analyticsSource: analyticsSource,
        reportSource: reportSource,
      );
      if (!context.mounted) return;

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ComparisonReportScreen(
            title: '${breedA.name} vs ${breedB.name}',
            markdownContent: markdownContent,
          ),
          settings: const RouteSettings(name: 'ComparisonReportScreen'),
        ),
      );
    }

    Future<void> openPaywall(
      BuildContext context,
      ComparisonCubit comparisonCubit,
    ) async {
      await HapticFeedback.mediumImpact();
      if (!context.mounted) return;

      final success = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => PaywallPage(
            analyticsSource: analyticsSource,
            comparisonPreview: ComparisonPaywallPreview(
              breedAName: breedA.name,
              breedBName: breedB.name,
            ),
          ),
          fullscreenDialog: true,
          settings: const RouteSettings(name: 'ComparisonPaywallPage'),
        ),
      );

      if (success ?? false) {
        await comparisonCubit.generateComparisonWithRetry(
          breedA.name,
          breedB.name,
          breed1Id: breedA.id,
          breed2Id: breedB.id,
          analyticsSource: analyticsSource,
        );
      }
    }

    Future<void> requestComparison(ComparisonCubit comparisonCubit) async {
      await comparisonCubit.logReportCtaTapped(
        breed1: breedA.name,
        breed2: breedB.name,
        analyticsSource: analyticsSource,
      );
      await comparisonCubit.generateComparison(
        breedA.name,
        breedB.name,
        breed1Id: breedA.id,
        breed2Id: breedB.id,
        analyticsSource: analyticsSource,
      );
    }

    return BlocConsumer<ComparisonCubit, ComparisonState>(
      listener: (context, state) async {
        final comparisonCubit = context.read<ComparisonCubit>();

        if (state is ComparisonPremiumRequired) {
          await openPaywall(context, comparisonCubit);
        } else if (state is ComparisonSuccess) {
          await openReport(
            context,
            comparisonCubit,
            state.report.markdownContent,
            state.report.source,
          );
        } else if (state is ComparisonAccountRequired) {
          await comparisonCubit.logAccountRequired(
            analyticsSource: analyticsSource,
          );
          if (!context.mounted) return;
          await Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => LoginPage(analyticsSource: analyticsSource),
              settings: const RouteSettings(name: 'LoginPage'),
            ),
          );

          if (!context.mounted) return;
          if (context.read<AuthCubit>().state.status ==
              AuthStatus.authenticated) {
            await comparisonCubit.generateComparison(
              breedA.name,
              breedB.name,
              breed1Id: breedA.id,
              breed2Id: breedB.id,
              analyticsSource: analyticsSource,
            );
          } else {
            comparisonCubit.reset();
          }
        }
      },
      builder: (context, state) {
        final comparisonCubit = context.read<ComparisonCubit>();

        return switch (state) {
          ComparisonAvailable() => _ReportReadyCard(
            onTap: () => comparisonCubit.showUnlockedReport(
              breed1: breedA.name,
              breed2: breedB.name,
              analyticsSource: analyticsSource,
            ),
          ),
          ComparisonSuccess(:final report) => _ReportReadyCard(
            onTap: () => openReport(
              context,
              comparisonCubit,
              report.markdownContent,
              report.source,
            ),
          ),
          ComparisonLoading(:final isPostPurchase) => _ComparisonLoadingCard(
            isPostPurchase: isPostPurchase,
          ),
          ComparisonAccountRequired() => const _ComparisonLoadingCard(),
          ComparisonFailure(:final message) => _ComparisonFailureCard(
            message: localizedErrorMessage(context, message),
            onRetry: () => requestComparison(comparisonCubit),
          ),
          ComparisonPremiumRequired() => _ComparisonPremiumCard(
            breedAName: breedA.name,
            breedBName: breedB.name,
            onTap: () => openPaywall(context, comparisonCubit),
          ),
          ComparisonInitial() => _ComparisonCtaCard(
            breedAName: breedA.name,
            breedBName: breedB.name,
            onTap: () => requestComparison(comparisonCubit),
          ),
        };
      },
    );
  }
}

class _ComparisonCtaCard extends StatelessWidget {
  const _ComparisonCtaCard({
    required this.breedAName,
    required this.breedBName,
    required this.onTap,
  });

  final String breedAName;
  final String breedBName;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            context.l10n.comparisonAiReportTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.comparisonAiReportDescription(
              breedAName,
              breedBName,
            ),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.comparisonOneCredit,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.compare_arrows_rounded),
              label: Text(context.l10n.comparisonUnlock),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportReadyCard extends StatelessWidget {
  const _ReportReadyCard({required this.onTap});

  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.green, size: 44),
          const SizedBox(height: 10),
          Text(
            context.l10n.comparisonUnlocked,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.comparisonUnlockedDescription,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.description_outlined),
            label: Text(context.l10n.comparisonViewFull),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonLoadingCard extends StatelessWidget {
  const _ComparisonLoadingCard({this.isPostPurchase = false});

  final bool isPostPurchase;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            isPostPurchase
                ? context.l10n.paywallPaymentConfirmed
                : context.l10n.paywallPreparingComparison,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ComparisonFailureCard extends StatelessWidget {
  const _ComparisonFailureCard({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red, size: 40),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(context.l10n.tryAgain),
          ),
        ],
      ),
    );
  }
}

class _ComparisonPremiumCard extends StatelessWidget {
  const _ComparisonPremiumCard({
    required this.breedAName,
    required this.breedBName,
    required this.onTap,
  });

  final String breedAName;
  final String breedBName;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return _ComparisonCtaCard(
      breedAName: breedAName,
      breedBName: breedBName,
      onTap: onTap,
    );
  }
}
