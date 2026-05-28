import 'package:dogality/features/premium/domain/repositories/premium_repository.dart';

class PurchasePremium {
  PurchasePremium({
    required this.repository,
  });

  final PremiumRepository repository;

  Future<void> call() {
    return repository.purchase();
  }
}
