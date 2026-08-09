abstract class WalletRepository {
  Future<bool> hasAccessToAiFeature();

  Future<int> getReportCredits();

  Future<bool> waitForCreditIncrease({
    required int previousCredits,
    Duration timeout = const Duration(seconds: 90),
  });
}
