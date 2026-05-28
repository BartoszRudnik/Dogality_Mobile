import 'package:dogality/features/premium/domain/entities/premium_status.dart';

abstract class PremiumRepository {
  Future<PremiumStatus> getStatus();
  Future<void> purchase();
  Future<void> restore();
}
