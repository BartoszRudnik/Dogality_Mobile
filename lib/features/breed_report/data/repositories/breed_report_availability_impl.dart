import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/breed_report/data/datasources/breed_report_datasource.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/breed_report/domain/repositories/breed_report_availability_repository.dart';

class BreedReportAvailabilityRepositoryImpl
    implements BreedReportAvailabilityRepository {
  BreedReportAvailabilityRepositoryImpl({
    required BreedReportDatasource breedReportRemoteDataSource,
  }) : _breedReportDataSource = breedReportRemoteDataSource;

  final BreedReportDatasource _breedReportDataSource;

  @override
  Future<Result<BreedReport, AppFailure>> checkBreedReportAvailability(
    String breedId, [
    BreedReportPersonalization? personalization,
  ]) async {
    try {
      final cachedData = await _breedReportDataSource.fetchExistingBreedReport(
        breedId: breedId,
        personalization: personalization,
      );

      if (cachedData != null) {
        final report = BreedReport.fromJson(cachedData);
        return Success(report);
      }

      return const Failure(ServerFailure('Report not found'));
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        return const Failure(
          QuotaFailure(),
        );
      }
      return Failure(ServerFailure(e.message ?? 'Server Error'));
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }
}
