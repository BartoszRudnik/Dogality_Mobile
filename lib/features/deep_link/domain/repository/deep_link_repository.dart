abstract interface class DeepLinkRepository {
  Stream<Uri> get linkStream;
  Future<Uri?> getInitialLink();
}
