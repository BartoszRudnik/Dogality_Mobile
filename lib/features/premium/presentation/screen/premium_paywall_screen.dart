import 'package:auto_size_text/auto_size_text.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/breed_report/presentation/widget/benefit_row.dart';
import 'package:dogality/features/breed_report/presentation/widget/package_card.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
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
    super.key,
  });

  final String source;
  final String? dogName;
  final String? nextPlanTitle;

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

      if (pkg == null) {
        return;
      }

      final cubit = context.read<PremiumCubit>();

      await sl<AnalyticsService>().logMyDogsPurchaseStarted(
        source: source,
        packageId: pkg.storeProduct.identifier,
        isAuthenticated:
            context.read<AuthCubit>().state.status == AuthStatus.authenticated,
      );

      await cubit.purchase(pkg);
    }

    useEffect(
      () {
        fetchOfferings().ignore();
        sl<AnalyticsService>().logPaywallViewed(source: source).ignore();
        return null;
      },
      [],
    );

    final packagesReady =
        monthlyPackage.value != null || yearlyPackage.value != null;

    return BlocConsumer<PremiumCubit, PremiumState>(
      listener: (context, state) async {
        final scaffoldMessenger = ScaffoldMessenger.of(context);

        if (state.hasAccess && selectedPackage.value != null) {
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text('My Dogs Premium unlocked! 🎉'),
              behavior: SnackBarBehavior.fixed,
            ),
          );

          final navigator = Navigator.of(context);

          await sl<AnalyticsService>().logMyDogsPurchaseSuccess(
            source: source,
            productId: selectedPackage.value!.storeProduct.identifier,
            price: selectedPackage.value!.storeProduct.price,
            currency: selectedPackage.value!.storeProduct.currencyCode,
          );

          navigator.pop(true);
        }

        if (state.errorMessage != null &&
            state.errorMessage!.isNotEmpty &&
            selectedPackage.value != null) {
          await sl<AnalyticsService>().logMyDogsPurchaseFailed(
            source: 'Premium Paywall',
            packageId: selectedPackage.value!.storeProduct.identifier,
            errorCode: state.errorMessage ?? 'Unknown Error',
          );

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
        final isBusy = isLoadingPackages.value || state.isLoading;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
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
                              ? 'Unlock My Dogs Premium'
                              : 'Unlock ${dogName!}’s next step',
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          nextPlanTitle == null
                              ? "Build your dog's routine with full access to plans, profiles, and progress."
                              : 'Keep ${dogName!} moving with “$nextPlanTitle” and every plan that follows.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white60,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const BenefitRow(text: 'Unlimited dog profiles'),
                        const BenefitRow(text: 'All training plans unlocked'),
                        const BenefitRow(text: 'Full progress and insights'),
                        const SizedBox(height: 16),
                        if (isBusy)
                          const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          )
                        else if (hasOfferingsError.value) ...[
                          const SizedBox(height: 24),
                          const Center(
                            child: Text(
                              'We could not load subscription options. Please check your connection and try again.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: OutlinedButton.icon(
                              onPressed: fetchOfferings,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Try again'),
                            ),
                          ),
                        ] else if (packagesReady) ...[
                          if (monthlyPackage.value != null)
                            PackageCard(
                              title: '📅 Monthly',
                              subtitle: 'Flexible monthly access',
                              priceString: monthlyPackage
                                  .value!
                                  .storeProduct
                                  .priceString,
                              isSelected:
                                  selectedPackage.value == monthlyPackage.value,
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
                              title: '🏆 Yearly',
                              subtitle: 'Best value for long-term progress',
                              priceString:
                                  yearlyPackage.value!.storeProduct.priceString,
                              isSelected:
                                  selectedPackage.value == yearlyPackage.value,
                              badge: 'BEST VALUE',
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
                                    ? 'Select a plan'
                                    : _purchaseLabel(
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
                              child: const Text(
                                'Restore purchases',
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ),
                          ),
                        ] else
                          const Center(
                            child: Text(
                              'Loading plans...',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        const SizedBox(height: 4),
                        Center(
                          child: Text(
                            'Auto-renewable. Cancel anytime in App Store settings.',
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
                                  text: 'Terms and Conditions',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () async {
                                      await _launchUrl(
                                        'https://bartoszrudnik.github.io/dogality/terms_and_conditions',
                                        context,
                                      );
                                    },
                                ),
                                const TextSpan(text: ' and '),
                                TextSpan(
                                  text: 'Privacy Policy',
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
        );
      },
    );
  }

  String _purchaseLabel(Package selected, Package? yearly) {
    final cadence = selected == yearly
        ? 'yearly subscription'
        : 'monthly subscription';
    return 'Continue with $cadence · ${selected.storeProduct.priceString}';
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
            content: Text('Could not launch $url'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.fixed,
            action: SnackBarAction(
              label: 'OK',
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
