import 'package:dogality/features/premium/data/datasources/premium_remote_data_source.dart';
import 'package:dogality/features/premium/data/models/premium_status_model.dart';
import 'package:dogality/features/premium/domain/entities/premium_status.dart';
import 'package:dogality/features/premium/domain/repositories/premium_repository.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class PremiumRepositoryImpl implements PremiumRepository {
  PremiumRepositoryImpl({
    required this.remoteDataSource,
  });

  static const String _entitlementId = 'my_dogs_premium';

  final PremiumRemoteDataSource remoteDataSource;

  @override
  Future<PremiumStatus> getStatus() async {
    final customerInfo = await remoteDataSource.getCustomerInfo();
    final entitlement = customerInfo.entitlements.active[_entitlementId];

    if (entitlement == null) {
      return PremiumStatusModel.inactive();
    }

    return PremiumStatusModel.active(
      productId: entitlement.productIdentifier,
      expiresAt: entitlement.expirationDate != null
          ? DateTime.tryParse(entitlement.expirationDate!)
          : null,
    );
  }

  @override
  Future<PurchaseResult> purchase(Package package) =>
      remoteDataSource.purchasePackage(package);

  @override
  Future<void> restore() async {
    await remoteDataSource.restorePurchases();
  }
}
