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

    final cachedReport = await _loadCachedReport(
      breedId: breedId,
      personalization: personalization,
    );

    if (cachedReport != null) {
      emit(BreedReportLoaded(cachedReport, source: BreedReportSource.cache));
      return;
    }

    await _generateNewReport(
      breedName: breedName,
      breedId: breedId,
      personalization: personalization,
      attempt: 1,
    );
  }

  Future<BreedReport?> _loadCachedReport({
    required String breedId,
    BreedReportPersonalization? personalization,
  }) async {
    final result = await _breedReportRepository.getCachedBreedReport(
      breedId,
      personalization,
    );

    return switch (result) {
      Success(value: final report) => report,
      Failure() => null,
    };
  }

  Future<void> _generateNewReport({
    required String breedName,
    required String breedId,
    required int attempt,
    BreedReportPersonalization? personalization,
  }) async {
    await _analyticsService.logReportGenerationStarted(
      breedId: breedId,
      attempt: attempt,
    );

    final result = await _breedReportRepository.generateBreedReport(
      breedName,
      breedId,
      personalization,
    );

    switch (result) {
      case Success(value: final report):
        await _analyticsService.logReportGenerationCompleted(
          breedId: breedId,
          attempt: attempt,
        );

        emit(BreedReportLoaded(report, source: BreedReportSource.generated));

        await _reviewService.recordPositiveAction();
      case Failure(error: final failure):
        await _analyticsService.logReportGenerationFailed(
          breedId: breedId,
          attempt: attempt,
          errorCode: _analyticsErrorCode(failure),
        );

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

    final cachedReport = await _loadCachedReport(
      breedId: breedId,
      personalization: personalization,
    );

    if (cachedReport != null) {
      emit(BreedReportLoaded(cachedReport, source: BreedReportSource.cache));
      return;
    }

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(seconds: retryDelays[attempt - 1]));
      }

      final attemptNumber = attempt + 1;
      await _analyticsService.logReportGenerationStarted(
        breedId: breedId,
        attempt: attemptNumber,
      );

      final result = await _breedReportRepository.generateBreedReport(
        breedName,
        breedId,
        personalization,
      );

      switch (result) {
        case Success(value: final report):
          await _analyticsService.logReportGenerationCompleted(
            breedId: breedId,
            attempt: attemptNumber,
          );

          emit(BreedReportLoaded(report, source: BreedReportSource.generated));

          await _reviewService.recordPositiveAction();

          return;
        case Failure(error: final failure):
          await _analyticsService.logReportGenerationFailed(
            breedId: breedId,
            attempt: attemptNumber,
            errorCode: _analyticsErrorCode(failure),
          );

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
      case Failure(error: ReportNotFoundFailure()):
        emit(BreedReportMissing());
      case Failure(error: final failure):
        emit(BreedReportError(failure.message));
    }
  }

  void setLoadedBreedReport(
    BreedReport report, {
    BreedReportSource source = BreedReportSource.cache,
  }) {
    emit(BreedReportLoaded(report, source: source));
  }

  String _analyticsErrorCode(AppFailure failure) {
    return switch (failure) {
      QuotaFailure() => 'quota_exhausted',
      AuthFailure() => 'unauthenticated',
      ServerFailure() => 'server_error',
      _ => 'unknown',
    };
  }
}
