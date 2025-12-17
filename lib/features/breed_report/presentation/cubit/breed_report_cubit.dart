import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/repositories/breed_report_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'breed_report_state.dart';

class BreedReportCubit extends Cubit<BreedReportState> {
  BreedReportCubit({
    required BreedReportRepository breedReportRepository,
    required AnalyticsService analyticsService,
  }) : _analyticsService = analyticsService,
       _breedReportRepository = breedReportRepository,
       super(BreedReportInitial());

  final BreedReportRepository _breedReportRepository;
  final AnalyticsService _analyticsService;

  Future<void> generateBreedReport({
    required String breedName,
    required String breedId,
  }) async {
    emit(BreedReportLoading());

    final result = await _breedReportRepository.generateBreedReport(
      breedName,
      breedId,
    );

    switch (result) {
      case Success(value: final report):
        await _analyticsService.logReportGenerated(
          breedId: breedId,
          breedName: breedName,
        );

        emit(BreedReportLoaded(report));

      case Failure(error: final failure):
        emit(BreedReportError(failure.message));
    }
  }

  void setLoadedBreedReport(BreedReport report) {
    emit(BreedReportLoaded(report));
  }
}
