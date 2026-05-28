import 'package:dogality/features/premium/data/datasources/premium_remote_data_source.dart';
import 'package:dogality/features/premium/data/models/premium_status_model.dart';
import 'package:dogality/features/premium/domain/entities/premium_status.dart';
import 'package:dogality/features/premium/domain/repositories/premium_repository.dart';

class MyDogsPremiumRepositoryImpl implements PremiumRepository {
  MyDogsPremiumRepositoryImpl({
    required this.remoteDataSource,
  });
  static const String _entitlementId = 'my_dogs_premium';
  static const String _offeringId = 'my_dogs';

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
      expiresAt: entitlement.expirationDate != null ? DateTime.tryParse(entitlement.expirationDate!) : null,
    );
  }

  @override
  Future<void> purchase() async {
    final offerings = await remoteDataSource.getOfferings();
    final offering = offerings.getOffering(_offeringId) ?? offerings.current;

    if (offering == null || offering.availablePackages.isEmpty) {
      throw Exception('My Dogs offering not found');
    }

    final package = offering.availablePackages.first;
    await remoteDataSource.purchasePackage(package);
  }

  @override
  Future<void> restore() async {
    await remoteDataSource.restorePurchases();
  }
}
