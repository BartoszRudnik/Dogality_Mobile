abstract class WalletRepository {
  Future<bool> hasAccessToAiFeature();
  Future<void> consumeCredit();
}
