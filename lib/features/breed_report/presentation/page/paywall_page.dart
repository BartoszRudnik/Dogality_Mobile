import 'dart:async';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/storage_service.dart';
import 'package:dogality/features/breed_report/presentation/widget/benefit_row.dart';
import 'package:dogality/features/breed_report/presentation/widget/offerings_error_card.dart';
import 'package:dogality/features/breed_report/presentation/widget/package_card.dart';
import 'package:dogality/features/breed_report/presentation/widget/pending_credit_confirmation_card.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ReportPaywallPreview {
  const ReportPaywallPreview({
    required this.breedName,
    required this.matchPercentage,
    required this.matchReasons,
    required this.warnings,
  });

  final String breedName;
  final int? matchPercentage;
  final List<String> matchReasons;
  final List<String> warnings;
}

class ComparisonPaywallPreview {
  const ComparisonPaywallPreview({
    required this.breedAName,
    required this.breedBName,
  });

  final String breedAName;
  final String breedBName;
}

enum _PurchaseProgress { purchasing, checkingCredits }

class PaywallPage extends HookWidget {
  const PaywallPage({
    this.analyticsSource = 'breed_details',
    this.reportPreview,
    this.comparisonPreview,
    super.key,
  });

  final String analyticsSource;
  final ReportPaywallPreview? reportPreview;
  final ComparisonPaywallPreview? comparisonPreview;

  @override
  Widget build(BuildContext context) {
    final isLoading = useState(false);
    final starterPackage = useState<Package?>(null);
    final decisionPackage = useState<Package?>(null);
    final selectedPackage = useState<Package?>(null);
    final isLoadingOfferings = useState(true);
    final hasOfferingsError = useState(false);
    final pendingPurchase = useState<PendingCreditPurchase?>(null);
    final purchaseProgress = useState(_PurchaseProgress.purchasing);

    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isComparison = comparisonPreview != null;
    final reportType = isComparison
        ? AnalyticsService.reportTypeComparison
        : analyticsSource == 'family_quiz_addendum'
        ? AnalyticsService.reportTypeFamilyAddendum
        : AnalyticsService.reportTypeBreed;

    Future<void> fetchOfferings() async {
      isLoadingOfferings.value = true;
      hasOfferingsError.value = false;

      try {
        final offerings = await Purchases.getOfferings();
        final packages = offerings.current?.availablePackages ?? [];

        Package? nextStarterPackage;
        Package? nextDecisionPackage;

        for (final pkg in packages) {
          final id = pkg.storeProduct.identifier;
          if (id == 'com.rudnik.dogality.starter') {
            nextStarterPackage = pkg;
          } else if (id == 'com.rudnik.dogality.decision') {
            nextDecisionPackage = pkg;
          }
        }

        starterPackage.value = nextStarterPackage;
        decisionPackage.value = nextDecisionPackage;
        selectedPackage.value ??= nextStarterPackage ?? nextDecisionPackage;
        hasOfferingsError.value =
            nextStarterPackage == null && nextDecisionPackage == null;
      } on Exception catch (_) {
        hasOfferingsError.value = true;
      } finally {
        isLoadingOfferings.value = false;
      }
    }

    Future<bool> confirmCredits({
      required PendingCreditPurchase purchase,
      Duration timeout = const Duration(seconds: 90),
      bool showPendingMessage = true,
    }) async {
      final walletRepository = sl<WalletRepository>();
      final currentCredits = await walletRepository.getReportCredits();
      final backendConfirmed =
          currentCredits > purchase.previousCredits ||
          await walletRepository.waitForCreditIncrease(
            previousCredits: purchase.previousCredits,
            timeout: timeout,
          );

      if (!context.mounted) return false;

      if (!backendConfirmed) {
        if (showPendingMessage) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.paywallCreditConfirmationPending),
              behavior: SnackBarBehavior.fixed,
            ),
          );
        }
        return false;
      }

      try {
        await sl<AnalyticsService>().logCreditGranted(
          packageId: purchase.packageId,
          source: purchase.analyticsSource,
          reportType: purchase.reportType,
          transactionId: purchase.transactionId,
        );
      } on Exception catch (_) {}

      await sl<StorageService>().clearPendingCreditPurchase(
        userId: purchase.userId,
      );
      pendingPurchase.value = null;

      if (!context.mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.paywallCreditsAdded),
          behavior: SnackBarBehavior.fixed,
        ),
      );

      Navigator.of(context).pop(true);
      return true;
    }

    Future<void> purchase() async {
      final pkg = selectedPackage.value;
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (pkg == null || userId == null) return;

      isLoading.value = true;
      purchaseProgress.value = _PurchaseProgress.purchasing;

      final scaffoldMessenger = ScaffoldMessenger.of(context);

      try {
        final credits = await sl<WalletRepository>().getReportCredits();

        unawaited(
          sl<AnalyticsService>().logPurchaseStarted(
            source: analyticsSource,
            packageId: pkg.storeProduct.identifier,
            reportType: reportType,
          ),
        );

        final purchaseResult = await Purchases.purchase(
          PurchaseParams.package(pkg),
        );
        purchaseProgress.value = _PurchaseProgress.checkingCredits;

        final completedPurchase = PendingCreditPurchase(
          userId: userId,
          packageId: pkg.storeProduct.identifier,
          previousCredits: credits,
          analyticsSource: analyticsSource,
          purchasedAt: DateTime.now().toUtc(),
          reportType: reportType,
          transactionId: purchaseResult.storeTransaction.transactionIdentifier,
        );
        pendingPurchase.value = completedPurchase;

        try {
          await sl<StorageService>().savePendingCreditPurchase(
            completedPurchase,
          );
        } on Exception catch (_) {
          if (context.mounted) {
            scaffoldMessenger.showSnackBar(
              SnackBar(
                content: Text(l10n.paywallRecoveryNotSaved),
                behavior: SnackBarBehavior.fixed,
              ),
            );
          }
        }

        try {
          await sl<AnalyticsService>().logPurchaseCompleted(
            productId: pkg.storeProduct.identifier,
            price: pkg.storeProduct.price,
            currency: pkg.storeProduct.currencyCode,
            source: analyticsSource,
            transactionId:
                purchaseResult.storeTransaction.transactionIdentifier,
            reportType: reportType,
          );
        } on Exception catch (_) {}

        try {
          await confirmCredits(purchase: completedPurchase);
        } on Exception catch (_) {
          if (context.mounted) {
            scaffoldMessenger.showSnackBar(
              SnackBar(
                content: Text(l10n.paywallCreditCheckUnavailable),
                behavior: SnackBarBehavior.fixed,
              ),
            );
          }
        }
      } on PurchasesErrorCode catch (e) {
        if (e != PurchasesErrorCode.purchaseCancelledError) {
          unawaited(
            sl<AnalyticsService>().logPurchaseFailed(
              packageId: pkg.storeProduct.identifier,
              errorCode: e.name,
              source: analyticsSource,
              reportType: reportType,
            ),
          );
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text(l10n.paywallPurchaseFailed),
              behavior: SnackBarBehavior.fixed,
              backgroundColor: Colors.red,
            ),
          );
        }
      } on Exception catch (e) {
        unawaited(
          sl<AnalyticsService>().logPurchaseFailed(
            packageId: pkg.storeProduct.identifier,
            errorCode: e.runtimeType.toString(),
            source: analyticsSource,
            reportType: reportType,
          ),
        );

        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text(l10n.paywallPurchaseFailed),
            behavior: SnackBarBehavior.fixed,
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        isLoading.value = false;
      }
    }

    Future<void> recheckCredits() async {
      final purchase = pendingPurchase.value;
      if (purchase == null) return;

      isLoading.value = true;
      purchaseProgress.value = _PurchaseProgress.checkingCredits;

      try {
        await confirmCredits(purchase: purchase);
      } finally {
        isLoading.value = false;
      }
    }

    Future<void> restorePendingPurchase() async {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      final storedPurchase = sl<StorageService>().pendingCreditPurchaseForUser(
        userId,
      );
      if (storedPurchase == null) return;

      pendingPurchase.value = storedPurchase;
      isLoading.value = true;
      purchaseProgress.value = _PurchaseProgress.checkingCredits;

      try {
        await confirmCredits(
          purchase: storedPurchase,
          timeout: const Duration(seconds: 8),
          showPendingMessage: false,
        );
      } finally {
        if (context.mounted) isLoading.value = false;
      }
    }

    useEffect(
      () {
        fetchOfferings().ignore();
        restorePendingPurchase().ignore();
        sl<AnalyticsService>()
            .logPaywallViewed(source: analyticsSource, reportType: reportType)
            .ignore();
        return null;
      },
      [],
    );

    final packagesReady =
        starterPackage.value != null || decisionPackage.value != null;
    final starterUnitPrice = starterPackage.value == null
        ? null
        : _formatPrice(
            starterPackage.value!.storeProduct.price,
            starterPackage.value!.storeProduct.currencyCode,
          );
    final decisionUnitPrice = decisionPackage.value == null
        ? null
        : _formatPrice(
            decisionPackage.value!.storeProduct.price / 5,
            decisionPackage.value!.storeProduct.currencyCode,
          );
    final decisionSavings = _decisionSavings(
      context,
      starterPackage.value,
      decisionPackage.value,
    );

    void selectPackage(Package package) {
      selectedPackage.value = package;
      sl<AnalyticsService>()
          .logPackageSelected(
            source: analyticsSource,
            packageId: package.storeProduct.identifier,
            reportType: reportType,
          )
          .ignore();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: DogalityContent(
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.3,
                child: Image.network(
                  'https://images.unsplash.com/photo-1583512603805-3cc6b41f3edb?auto=format&fit=crop&w=800&q=80',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isComparison
                          ? l10n.paywallUnlockComparison
                          : l10n.paywallUnlockPlan,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isComparison
                          ? l10n.paywallComparisonOneCredit
                          : l10n.paywallOneTimeCredits,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white60,
                      ),
                    ),
                    if (reportPreview != null) ...[
                      const SizedBox(height: 20),
                      _ReportPreviewCard(preview: reportPreview!),
                    ],
                    if (comparisonPreview != null) ...[
                      const SizedBox(height: 20),
                      _ComparisonPreviewCard(preview: comparisonPreview!),
                    ],
                    const SizedBox(height: 24),
                    BenefitRow(
                      text: isComparison
                          ? l10n.paywallComparisonBenefitVerdict
                          : l10n.paywallPlanBenefitFit,
                    ),
                    BenefitRow(
                      text: isComparison
                          ? l10n.paywallComparisonBenefitNeeds
                          : l10n.paywallPlanBenefitGuidance,
                    ),
                    BenefitRow(
                      text: isComparison
                          ? l10n.paywallComparisonBenefitTradeoffs
                          : l10n.paywallPlanBenefitChecklist,
                    ),
                    const SizedBox(height: 28),
                    if (isLoading.value)
                      _PurchaseProgressCard(
                        progress: purchaseProgress.value,
                        preparesComparison: isComparison,
                      )
                    else if (pendingPurchase.value != null)
                      PendingCreditConfirmationCard(onRecheck: recheckCredits)
                    else if (isLoadingOfferings.value)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    else if (hasOfferingsError.value)
                      OfferingsErrorCard(onRetry: fetchOfferings)
                    else if (packagesReady) ...[
                      if (starterPackage.value != null)
                        PackageCard(
                          title: l10n.paywallStarterPack,
                          subtitle: l10n.paywallStarterSubtitle,
                          priceString:
                              starterPackage.value!.storeProduct.priceString,
                          unitPriceString: l10n.paywallPerReport(
                            starterUnitPrice!,
                          ),
                          isSelected:
                              selectedPackage.value == starterPackage.value,
                          onTap: () => selectPackage(starterPackage.value!),
                        ),
                      const SizedBox(height: 12),
                      if (decisionPackage.value != null)
                        PackageCard(
                          title: l10n.paywallDecisionPack,
                          subtitle: l10n.paywallDecisionSubtitle,
                          priceString:
                              decisionPackage.value!.storeProduct.priceString,
                          unitPriceString: l10n.paywallPerReport(
                            decisionUnitPrice!,
                          ),
                          savingsText: decisionSavings,
                          isSelected:
                              selectedPackage.value == decisionPackage.value,
                          badge: l10n.paywallBestValue,
                          onTap: () => selectPackage(decisionPackage.value!),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: selectedPackage.value == null
                              ? null
                              : purchase,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: AppColors.primary
                                .withValues(
                                  alpha: 0.4,
                                ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            selectedPackage.value != null
                                ? l10n.paywallBuyFor(
                                    selectedPackage
                                        .value!
                                        .storeProduct
                                        .priceString,
                                  )
                                : l10n.paywallSelectPack,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        l10n.paywallCreditsNeverExpire,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white38,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: l10n.termsOfService,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () async {
                                  await _launchUrl(
                                    'https://bartoszrudnik.github.io/dogality/terms_of_service',
                                    context,
                                  );
                                },
                            ),
                            TextSpan(text: l10n.paywallTermsConnector),
                            TextSpan(
                              text: l10n.privacyPolicy,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () async {
                                  await _launchUrl(
                                    'https://bartoszrudnik.github.io/dogality/privacy_policy',
                                    context,
                                  );
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double price, String currencyCode) {
    return NumberFormat.simpleCurrency(name: currencyCode).format(price);
  }

  String? _decisionSavings(
    BuildContext context,
    Package? starterPackage,
    Package? decisionPackage,
  ) {
    if (starterPackage == null || decisionPackage == null) return null;
    if (starterPackage.storeProduct.currencyCode !=
        decisionPackage.storeProduct.currencyCode) {
      return null;
    }

    final fiveStarterReports = starterPackage.storeProduct.price * 5;
    final savings = fiveStarterReports - decisionPackage.storeProduct.price;
    if (savings <= 0) return null;

    final savingsPercent = (savings / fiveStarterReports * 100).round();
    final formattedSavings = _formatPrice(
      savings,
      decisionPackage.storeProduct.currencyCode,
    );

    return context.l10n.paywallDecisionSavings(
      formattedSavings,
      savingsPercent,
    );
  }

  Future<void> _launchUrl(String url, BuildContext context) async {
    final uri = Uri.parse(url);

    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } on Exception catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.paywallCouldNotOpenLink,
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.fixed,
            action: SnackBarAction(
              label: context.l10n.commonOk,
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    }
  }
}

class _ReportPreviewCard extends StatelessWidget {
  const _ReportPreviewCard({required this.preview});

  final ReportPaywallPreview preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reasons = preview.matchReasons.take(2).toList();
    final warning = preview.warnings.isEmpty ? null : preview.warnings.first;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.paywallReportPreview,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            preview.matchPercentage == null
                ? context.l10n.paywallOwnershipPlan(preview.breedName)
                : context.l10n.paywallMatchWithBreed(
                    preview.matchPercentage!,
                    preview.breedName,
                  ),
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (reasons.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              context.l10n.paywallWhyItWorks,
              style: theme.textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            ...reasons.map(
              (reason) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• $reason',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ],
          if (warning != null) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.paywallConsider(warning),
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.orange[200],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            context.l10n.paywallFullPlanPreview,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white60,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonPreviewCard extends StatelessWidget {
  const _ComparisonPreviewCard({required this.preview});

  final ComparisonPaywallPreview preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.paywallComparisonPreview,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${preview.breedAName} vs ${preview.breedBName}',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.paywallComparisonPreviewDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseProgressCard extends StatelessWidget {
  const _PurchaseProgressCard({
    required this.progress,
    required this.preparesComparison,
  });

  final _PurchaseProgress progress;
  final bool preparesComparison;

  @override
  Widget build(BuildContext context) {
    final paymentConfirmed = progress == _PurchaseProgress.checkingCredits;
    final nextStep = preparesComparison
        ? context.l10n.paywallPreparingComparison
        : context.l10n.paywallPreparingReport;

    return Center(
      child: Column(
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            paymentConfirmed
                ? context.l10n.paywallPaymentConfirmed
                : context.l10n.paywallCompletingPurchase,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          _PurchaseProgressStep(
            label: context.l10n.paywallPaymentConfirmed,
            isComplete: paymentConfirmed,
            isActive: !paymentConfirmed,
          ),
          _PurchaseProgressStep(
            label: context.l10n.paywallCheckingCreditsStep,
            isActive: paymentConfirmed,
          ),
          _PurchaseProgressStep(label: nextStep),
        ],
      ),
    );
  }
}

class _PurchaseProgressStep extends StatelessWidget {
  const _PurchaseProgressStep({
    required this.label,
    this.isComplete = false,
    this.isActive = false,
  });

  final String label;
  final bool isComplete;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isComplete || isActive ? AppColors.primary : Colors.white38;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isComplete
                ? Icons.check_circle_rounded
                : isActive
                ? Icons.more_horiz_rounded
                : Icons.circle_outlined,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
