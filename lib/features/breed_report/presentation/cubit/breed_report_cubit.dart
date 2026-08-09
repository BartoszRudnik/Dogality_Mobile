import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/breed_report/domain/repositories/breed_report_availability_repository.dart';
import 'package:dogality/features/breed_report/domain/repositories/breed_report_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'breed_report_state.dart';

class BreedReportCubit extends Cubit<BreedReportState> {
  BreedReportCubit({
    required BreedReportRepository breedReportRepository,
    required BreedReportAvailabilityRepository
    breedReportAvailabilityRepository,
    required AnalyticsService analyticsService,
    required ReviewService reviewService,
  }) : _reviewService = reviewService,
       _breedReportAvailabilityRepository = breedReportAvailabilityRepository,
       _analyticsService = analyticsService,
       _breedReportRepository = breedReportRepository,
       super(BreedReportInitial());

  final BreedReportRepository _breedReportRepository;
  final BreedReportAvailabilityRepository _breedReportAvailabilityRepository;
  final AnalyticsService _analyticsService;
  final ReviewService _reviewService;

  Future<void> generateBreedReport({
    required String breedName,
    required String breedId,
    BreedReportPersonalization? personalization,
  }) async {
    emit(BreedReportLoading());

    final result = await _breedReportRepository.generateBreedReport(
      breedName,
      breedId,
      personalization,
    );

    switch (result) {
      case Success(value: final report):
        await _analyticsService.logReportGenerated(
          breedId: breedId,
          breedName: breedName,
        );

        emit(
          BreedReportLoaded(
            report,
          ),
        );

        await _reviewService.recordPositiveAction();
      case Failure(error: final failure):
        if (failure is QuotaFailure) {
          emit(BreedReportPremiumRequired());
        } else if (failure is AuthFailure) {
          emit(BreedReportAccountRequired());
          emit(BreedReportError(failure.message));
        } else {
          emit(BreedReportError(failure.message));
        }
    }
  }

  Future<void> generateBreedReportWithRetry({
    required String breedName,
    required String breedId,
    BreedReportPersonalization? personalization,
  }) async {
    emit(BreedReportLoading());

    const maxAttempts = 5;
    const retryDelays = [2, 4, 8, 15];

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(seconds: retryDelays[attempt - 1]));
      }

      final result = await _breedReportRepository.generateBreedReport(
        breedName,
        breedId,
        personalization,
      );

      switch (result) {
        case Success(value: final report):
          await _analyticsService.logReportGenerated(
            breedId: breedId,
            breedName: breedName,
          );

          emit(
            BreedReportLoaded(
              report,
            ),
          );

          await _reviewService.recordPositiveAction();

          return;
        case Failure(error: final failure):
          if (failure is QuotaFailure) {
            continue;
          }

          if (failure is AuthFailure) {
            emit(BreedReportAccountRequired());
            emit(BreedReportError(failure.message));
            return;
          }

          emit(BreedReportError(failure.message));
          return;
      }
    }
  }

  Future<void> checkBreedReportAvailability(
    String breedId, [
    BreedReportPersonalization? personalization,
  ]) async {
    emit(BreedReportLoading());

    final result = await _breedReportAvailabilityRepository
        .checkBreedReportAvailability(
          breedId,
          personalization,
        );

    switch (result) {
      case Success(value: final report):
        emit(BreedReportAvailable(report));
      case Failure():
        emit(BreedReportMissing());
    }
  }

  void setLoadedBreedReport(BreedReport report) {
    emit(BreedReportLoaded(report));
  }
}
