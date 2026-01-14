abstract interface class BreedReportDatasource {
  Future<Map<String, dynamic>> generateBreedReport({
    required String breedName,
    required String breedId,
  });
  Future<Map<String, dynamic>?> fetchExistingBreedReport({
    required String breedId,
  });
}
