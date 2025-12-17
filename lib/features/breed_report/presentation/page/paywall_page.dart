import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_report/presentation/widget/benefit_row.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class PaywallPage extends HookWidget {
  const PaywallPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoading = useState(false);
    final monthlyPackage = useState<Package?>(null);

    final theme = Theme.of(context);

    Future<void> fetchOfferings() async {
      try {
        final offerings = await Purchases.getOfferings();

        if (offerings.current != null &&
            offerings.current!.availablePackages.isNotEmpty) {
          monthlyPackage.value = offerings.current!.availablePackages.first;
        }
      } on Exception catch (_) {}
    }

    Future<void> purchase() async {
      if (monthlyPackage.value == null) return;

      isLoading.value = true;

      try {
        final navigator = Navigator.of(context);

        final purchaseResult = await Purchases.purchase(
          PurchaseParams.package(monthlyPackage.value!),
        );

        final customerInfo = purchaseResult.customerInfo;

        if (customerInfo.entitlements.all['premium']?.isActive ?? false) {
          await sl<AnalyticsService>().logPurchaseSuccess(
            productId: monthlyPackage.value!.storeProduct.identifier,
            price: monthlyPackage.value!.storeProduct.price,
            currency: monthlyPackage.value!.storeProduct.currencyCode,
          );

          navigator.pop(true);
        }
      } on Exception catch (_) {
      } finally {
        isLoading.value = false;
      }
    }

    Future<void> restore() async {
      isLoading.value = true;

      try {
        final navigator = Navigator.of(context);
        final scaffoldMessenger = ScaffoldMessenger.of(context);

        final customerInfo = await Purchases.restorePurchases();

        if (customerInfo.entitlements.all['premium']?.isActive ?? false) {
          navigator.pop(true);
        } else {
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text('No active subscription found to restore.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.secondary,
            ),
          );
        }
      } on Exception catch (_) {
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      fetchOfferings().ignore();

      sl<AnalyticsService>()
          .logViewPaywall(source: 'breed_details')
          .ignore();

      return null;
    }, []);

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
                    'Unlock Full\nDogality Access',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const BenefitRow(text: 'Detailed AI Breed Reports'),
                  const BenefitRow(text: 'Training & Health Insights'),
                  const BenefitRow(text: 'Unlimited Breed Comparisons'),
                  const SizedBox(height: 32),
                  if (isLoading.value)
                    const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  else if (monthlyPackage.value != null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: purchase,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Start Premium (${monthlyPackage.value!.storeProduct.priceString})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else
                    const Center(
                      child: Text(
                        'Loading price...',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: restore,
                      child: const Text(
                        'Restore Purchases',
                        style: TextStyle(color: Colors.grey),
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
}
