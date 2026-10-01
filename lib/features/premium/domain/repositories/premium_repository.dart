import 'package:dogality/features/premium/domain/entities/premium_status.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

abstract class PremiumRepository {
  Future<PremiumStatus> getStatus();
  Future<PurchaseResult> purchase(Package package);
  Future<void> restore();
}
