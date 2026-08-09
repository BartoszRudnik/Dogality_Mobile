import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';

abstract interface class BreedReportAvailabilityRepository {
  Future<Result<BreedReport, AppFailure>> checkBreedReportAvailability(
    String breedId, [
    BreedReportPersonalization? personalization,
  ]);
}
