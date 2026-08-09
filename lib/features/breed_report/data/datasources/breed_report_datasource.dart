import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';

abstract interface class BreedReportDatasource {
  Future<Map<String, dynamic>> generateBreedReport({
    required String breedName,
    required String breedId,
    BreedReportPersonalization? personalization,
  });
  Future<Map<String, dynamic>?> fetchExistingBreedReport({
    required String breedId,
    BreedReportPersonalization? personalization,
  });
}
