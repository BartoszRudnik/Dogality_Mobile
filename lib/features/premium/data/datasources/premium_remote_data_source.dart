import 'package:dogality/core/services/purchase_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

abstract class PremiumRemoteDataSource {
  Future<CustomerInfo> getCustomerInfo();
  Future<Offerings> getOfferings();
  Future<PurchaseResult> purchasePackage(Package package);
  Future<void> restorePurchases();
}

class PremiumRemoteDataSourceImpl implements PremiumRemoteDataSource {
  PremiumRemoteDataSourceImpl({
    required this.purchaseService,
  });

  final PurchaseService purchaseService;

  @override
  Future<CustomerInfo> getCustomerInfo() {
    return purchaseService.getCustomerInfo();
  }

  @override
  Future<Offerings> getOfferings() {
    return purchaseService.getOfferings();
  }

  @override
  Future<PurchaseResult> purchasePackage(Package package) =>
      purchaseService.purchasePackage(package);

  @override
  Future<void> restorePurchases() async {
    await purchaseService.restorePurchases();
  }
}
