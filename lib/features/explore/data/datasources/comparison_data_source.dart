abstract class ComparisonDataSource {
  Future<Map<String, dynamic>> compareBreeds(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  });
  Future<Map<String, dynamic>?> fetchUnlockedComparison(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  });
}
