import 'package:dogality/features/premium/domain/entities/premium_status.dart';
import 'package:dogality/features/premium/domain/repositories/premium_repository.dart';

class GetPremiumStatus {
  GetPremiumStatus({
    required this.repository,
  });

  final PremiumRepository repository;

  Future<PremiumStatus> call() {
    return repository.getStatus();
  }
}
