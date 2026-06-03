import 'package:dogality/features/premium/domain/entities/premium_status.dart';

class PremiumStatusModel extends PremiumStatus {
  const PremiumStatusModel({
    required super.access,
    super.productId,
    super.expiresAt,
  });

  factory PremiumStatusModel.inactive() {
    return const PremiumStatusModel(
      access: PremiumAccess.inactive,
    );
  }

  factory PremiumStatusModel.active({
    required String productId,
    DateTime? expiresAt,
  }) {
    return PremiumStatusModel(
      access: PremiumAccess.active,
      productId: productId,
      expiresAt: expiresAt,
    );
  }
}
