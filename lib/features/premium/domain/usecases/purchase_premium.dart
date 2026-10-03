import 'package:dogality/features/premium/domain/repositories/premium_repository.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class PurchasePremium {
  PurchasePremium({
    required this.repository,
  });

  final PremiumRepository repository;

  Future<PurchaseResult> call(Package package) {
    return repository.purchase(package);
  }
}
