import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';

abstract interface class BreedReportRepository {
  Future<Result<BreedReport, AppFailure>> getCachedBreedReport(
    String breedId, [
    BreedReportPersonalization? personalization,
  ]);

  Future<Result<BreedReport, AppFailure>> generateBreedReport(
    String breedName,
    String breedId, [
    BreedReportPersonalization? personalization,
  ]);
}
