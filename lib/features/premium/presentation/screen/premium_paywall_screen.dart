import 'package:auto_size_text/auto_size_text.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/breed_report/presentation/widget/benefit_row.dart';
import 'package:dogality/features/breed_report/presentation/widget/package_card.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class PremiumPaywallScreen extends HookWidget {
  const PremiumPaywallScreen({
    this.source = 'my_dogs',
    this.dogName,
    this.nextPlanTitle,
    this.nextSessionTitle,
    this.planDays,
    super.key,
  });

  final String source;
  final String? dogName;
  final String? nextPlanTitle;
  final String? nextSessionTitle;
  final int? planDays;

  static const String _monthlyProductId =
      'com.rudnik.dogality.subscription.premium.monthly';
  static const String _yearlyProductId =
      'com.rudnik.dogality.subscription.premium.annually';

  @override
  Widget build(BuildContext context) {
    final isLoadingPackages = useState(false);
    final hasOfferingsError = useState(false);
    final monthlyPackage = useState<Package?>(null);
    final yearlyPackage = useState<Package?>(null);
    final selectedPackage = useState<Package?>(null);
    final isPurchasing = useState(false);

    final theme = Theme.of(context);

    Future<void> fetchOfferings() async {
      isLoadingPackages.value = true;
      hasOfferingsError.value = false;

      try {
        final offerings = await Purchases.getOfferings();

        final packages =
            offerings.getOffering('my_dogs')?.availablePackages ??
            offerings.current?.availablePackages ??
            [];

        for (final pkg in packages) {
          final id = pkg.storeProduct.identifier;

          if (id == _monthlyProductId) {
            monthlyPackage.value = pkg;
          } else if (id == _yearlyProductId) {
            yearlyPackage.value = pkg;
            selectedPackage.value ??= pkg;
          }
        }

        selectedPackage.value ??= monthlyPackage.value;
        if (monthlyPackage.value == null && yearlyPackage.value == null) {
          hasOfferingsError.value = true;
        }
      } on Exception catch (_) {
        hasOfferingsError.value = true;
      } finally {
        isLoadingPackages.value = false;
      }
    }

    Future<void> onPurchaseTap() async {
      final pkg = selectedPackage.value;

      if (pkg == null || isPurchasing.value) {
        return;
      }

      isPurchasing.value = true;
      final cubit = context.read<PremiumCubit>();

      try {
        await sl<AnalyticsService>().logMyDogsPurchaseStarted(
          source: source,
          packageId: pkg.storeProduct.identifier,
          isAuthenticated:
              context.read<AuthCubit>().state.status ==
              AuthStatus.authenticated,
        );
      } on Exception catch (_) {}

      final result = await cubit.purchase(pkg);
      if (result != null) {
        try {
          await sl<AnalyticsService>().logPremiumPurchaseCompleted(
            source: source,
            productId: pkg.storeProduct.identifier,
            transactionId: result.storeTransaction.transactionIdentifier,
            price: pkg.storeProduct.price,
            currency: pkg.storeProduct.currencyCode,
          );
        } on Exception catch (_) {}
      } else if (cubit.state.purchaseErrorCode case final errorCode?) {
        try {
          await sl<AnalyticsService>().logMyDogsPurchaseFailed(
            source: source,
            packageId: pkg.storeProduct.identifier,
            errorCode: errorCode,
          );
        } on Exception catch (_) {}
      }

      if (!context.mounted) return;
      isPurchasing.value = false;
      if (result != null && cubit.state.hasAccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.premiumUnlocked),
            behavior: SnackBarBehavior.fixed,
          ),
        );
        Navigator.of(context).pop(true);
      } else if (result != null && cubit.state.errorMessage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.premiumPurchasePending),
            behavior: SnackBarBehavior.fixed,
          ),
        );
      }
    }

    useEffect(
      () {
        fetchOfferings().ignore();
        sl<AnalyticsService>().logPremiumPaywallViewed(source: source).ignore();
        return null;
      },
      [],
    );

    final packagesReady =
        monthlyPackage.value != null || yearlyPackage.value != null;

    return BlocConsumer<PremiumCubit, PremiumState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) {
        final scaffoldMessenger = ScaffoldMessenger.of(context);

        if (state.errorMessage != null &&
            state.errorMessage!.isNotEmpty &&
            selectedPackage.value != null) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              behavior: SnackBarBehavior.fixed,
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final isBusy =
            isLoadingPackages.value || state.isLoading || isPurchasing.value;

        return Scaffold(
          backgroundColor: Colors.black,
          body: DogalityContent(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.3,
                    child: Image.network(
                      'https://images.unsplash.com/photo-1517849845537-4d257902454a?auto=format&fit=crop&w=800&q=80',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                          AutoSizeText(
                            dogName == null
                                ? context.l10n.premiumTitle
                                : context.l10n.premiumTitleWithDog(dogName!),
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dogName == null || nextPlanTitle == null
                                ? context.l10n.premiumDescription
                                : context.l10n.premiumDescriptionWithDog(
                                    dogName!,
                                    nextPlanTitle!,
                                  ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white60,
                            ),
                          ),
                          if (dogName != null &&
                              nextPlanTitle != null &&
                              nextSessionTitle != null &&
                              planDays != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.primary),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.trainingUnlockForDog(dogName!),
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    context.l10n.trainingUnlockRoutineDays(
                                      planDays!,
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    context.l10n.trainingNextGoal(
                                      nextSessionTitle!,
                                    ),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          BenefitRow(text: context.l10n.premiumBenefitProfiles),
                          BenefitRow(text: context.l10n.premiumBenefitPlans),
                          BenefitRow(text: context.l10n.premiumBenefitProgress),
                          const SizedBox(height: 16),
                          if (isBusy)
                            const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            )
                          else if (hasOfferingsError.value) ...[
                            const SizedBox(height: 24),
                            Center(
                              child: Text(
                                context.l10n.premiumOfferingsUnavailable,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: OutlinedButton.icon(
                                onPressed: fetchOfferings,
                                icon: const Icon(Icons.refresh),
                                label: Text(context.l10n.tryAgain),
                              ),
                            ),
                          ] else if (packagesReady) ...[
                            if (monthlyPackage.value != null)
                              PackageCard(
                                title: context.l10n.premiumMonthly,
                                subtitle: context.l10n.premiumMonthlySubtitle,
                                priceString: monthlyPackage
                                    .value!
                                    .storeProduct
                                    .priceString,
                                isSelected:
                                    selectedPackage.value ==
                                    monthlyPackage.value,
                                onTap: () async {
                                  await sl<AnalyticsService>()
                                      .logMyDogsPlanSelected(
                                        source: source,
                                        packageId: monthlyPackage
                                            .value!
                                            .storeProduct
                                            .identifier,
                                      );

                                  selectedPackage.value = monthlyPackage.value;
                                },
                              ),
                            const SizedBox(height: 8),
                            if (yearlyPackage.value != null)
                              PackageCard(
                                title: context.l10n.premiumYearly,
                                subtitle: context.l10n.premiumYearlySubtitle,
                                priceString: yearlyPackage
                                    .value!
                                    .storeProduct
                                    .priceString,
                                isSelected:
                                    selectedPackage.value ==
                                    yearlyPackage.value,
                                badge: context.l10n.paywallBestValue,
                                onTap: () async {
                                  await sl<AnalyticsService>()
                                      .logMyDogsPlanSelected(
                                        source: source,
                                        packageId: yearlyPackage
                                            .value!
                                            .storeProduct
                                            .identifier,
                                      );

                                  selectedPackage.value = yearlyPackage.value;
                                },
                              ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: selectedPackage.value != null
                                    ? onPurchaseTap
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  disabledBackgroundColor: AppColors.primary
                                      .withValues(alpha: 0.4),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  selectedPackage.value == null
                                      ? context.l10n.premiumSelectPlan
                                      : _purchaseLabel(
                                          context,
                                          selectedPackage.value!,
                                          yearlyPackage.value,
                                        ),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Center(
                              child: TextButton(
                                onPressed: () async {
                                  final premiumCubit = context
                                      .read<PremiumCubit>();

                                  await sl<AnalyticsService>()
                                      .logMyDogsRestoreTapped(
                                        source: source,
                                      );

                                  await premiumCubit.restore();
                                },
                                child: Text(
                                  context.l10n.premiumRestorePurchases,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ] else
                            Center(
                              child: Text(
                                context.l10n.premiumLoadingPlans,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          const SizedBox(height: 4),
                          Center(
                            child: Text(
                              context.l10n.premiumRenewalDisclosure,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                style: const TextStyle(color: Colors.white70),
                                children: [
                                  TextSpan(
                                    text: context.l10n.termsOfService,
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
                                  TextSpan(text: context.l10n.premiumAnd),
                                  TextSpan(
                                    text: context.l10n.privacyPolicy,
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _purchaseLabel(
    BuildContext context,
    Package selected,
    Package? yearly,
  ) {
    final l10n = context.l10n;
    final cadence = selected == yearly
        ? l10n.premiumYearlySubscription
        : l10n.premiumMonthlySubscription;
    return l10n.premiumContinueWithSubscription(
      cadence,
      selected.storeProduct.priceString,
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
            content: Text(context.l10n.paywallCouldNotOpenLink),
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
