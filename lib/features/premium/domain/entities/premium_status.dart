enum PremiumAccess {
  unknown,
  inactive,
  active,
}

class PremiumStatus {
  const PremiumStatus({
    required this.access,
    this.productId,
    this.expiresAt,
  });

  final PremiumAccess access;
  final String? productId;
  final DateTime? expiresAt;

  bool get isActive => access == PremiumAccess.active;
}
