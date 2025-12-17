abstract class BreedReportDatasource {
  Future<Map<String, dynamic>> generateReport({
    required String breedName,
    required String breedId,
  });
  Future<Map<String, dynamic>?> fetchExistingReport({
    required String breedId,
  });
}
