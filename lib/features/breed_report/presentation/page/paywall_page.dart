import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_report/presentation/widget/benefit_row.dart';
import 'package:dogality/features/breed_report/presentation/widget/package_card.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class PaywallPage extends HookWidget {
  const PaywallPage({
    this.analyticsSource = 'breed_details',
    super.key,
  });

  final String analyticsSource;

  @override
  Widget build(BuildContext context) {
    final isLoading = useState(false);
    final starterPackage = useState<Package?>(null);
    final decisionPackage = useState<Package?>(null);
    final selectedPackage = useState<Package?>(null);

    final theme = Theme.of(context);

    Future<void> fetchOfferings() async {
      try {
        final offerings = await Purchases.getOfferings();
        final packages = offerings.current?.availablePackages ?? [];

        for (final pkg in packages) {
          final id = pkg.storeProduct.identifier;
          if (id == 'com.rudnik.dogality.starter') {
            starterPackage.value = pkg;
          } else if (id == 'com.rudnik.dogality.decision') {
            decisionPackage.value = pkg;
            selectedPackage.value = pkg;
          }
        }
      } on Exception catch (_) {}
    }

    Future<void> purchase() async {
      final pkg = selectedPackage.value;
      if (pkg == null) return;

      isLoading.value = true;

      final scaffoldMessenger = ScaffoldMessenger.of(context);

      try {
        final navigator = Navigator.of(context);
        final scaffoldMessenger = ScaffoldMessenger.of(context);

        await Purchases.purchase(PurchaseParams.package(pkg));

        await sl<AnalyticsService>().logPurchaseSuccess(
          productId: pkg.storeProduct.identifier,
          price: pkg.storeProduct.price,
          currency: pkg.storeProduct.currencyCode,
        );

        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text('Credits added to your account! 🎉'),
            behavior: SnackBarBehavior.fixed,
          ),
        );

        navigator.pop(true);
      } on PurchasesErrorCode catch (e) {
        if (e != PurchasesErrorCode.purchaseCancelledError) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text('Purchase failed: ${e.name}'),
              behavior: SnackBarBehavior.fixed,
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(
      () {
        fetchOfferings().ignore();
        sl<AnalyticsService>().logViewPaywall(source: analyticsSource).ignore();
        return null;
      },
      [],
    );

    final packagesReady =
        starterPackage.value != null || decisionPackage.value != null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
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
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                  const Spacer(),
                  Text(
                    'Get AI Breed Reports',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'One-time purchase. No subscription.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white60,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const BenefitRow(text: 'Detailed AI Breed Reports'),
                  const BenefitRow(text: 'Training & Health Insights'),
                  const BenefitRow(text: 'Breed Comparisons'),
                  const SizedBox(height: 32),
                  if (isLoading.value)
                    const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  else if (packagesReady) ...[
                    if (starterPackage.value != null)
                      PackageCard(
                        title: '🐾 Starter Pack',
                        subtitle: '1 AI Report',
                        priceString:
                            starterPackage.value!.storeProduct.priceString,
                        isSelected:
                            selectedPackage.value == starterPackage.value,
                        onTap: () =>
                            selectedPackage.value = starterPackage.value,
                      ),

                    const SizedBox(height: 12),
                    if (decisionPackage.value != null)
                      PackageCard(
                        title: '🏆 Decision Pack',
                        subtitle: '5 AI Reports',
                        priceString:
                            decisionPackage.value!.storeProduct.priceString,
                        isSelected:
                            selectedPackage.value == decisionPackage.value,
                        badge: 'BEST VALUE',
                        onTap: () =>
                            selectedPackage.value = decisionPackage.value,
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: selectedPackage.value != null
                            ? purchase
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.primary.withValues(
                            alpha: 0.4,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          selectedPackage.value != null
                              ? 'Buy for ${selectedPackage.value!.storeProduct.priceString}'
                              : 'Select a pack',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ] else
                    const Center(
                      child: Text(
                        'Loading packs...',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Credits never expire. No recurring charges.',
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
                            text: 'Terms and Conditions',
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
                          const TextSpan(
                            text: ' and ',
                          ),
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
        ],
      ),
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
              'Could not launch $url',
            ),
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
