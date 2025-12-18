abstract class ComparisonDataSource {
  Future<Map<String, dynamic>> compareBreeds(String breed1, String breed2);
  Future<bool> checkIfUnlocked(String docId);
  Future<Map<String, dynamic>?> fetchGlobalComparison(String docId);
}
