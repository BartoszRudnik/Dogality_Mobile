import 'package:dogality/features/premium/domain/repositories/premium_repository.dart';

class RestorePremium {
  RestorePremium({
    required this.repository,
  });

  final PremiumRepository repository;

  Future<void> call() {
    return repository.restore();
  }
}
