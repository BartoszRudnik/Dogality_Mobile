import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/explore/data/models/comparison_result_model.dart';
import 'package:dogality/features/explore/domain/repositories/comparison_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'comparison_state.dart';

class ComparisonCubit extends Cubit<ComparisonState> {
  ComparisonCubit({
    required ComparisonRepository repository,
    required AnalyticsService analyticsService,
    required ReviewService reviewService,
  }) : _reviewService = reviewService,
       _analyticsService = analyticsService,
       _repository = repository,
       super(ComparisonInitial());

  final ComparisonRepository _repository;
  final AnalyticsService _analyticsService;
  final ReviewService _reviewService;

  Future<void> generateComparison(
    String breed1,
    String breed2,
  ) async {
    emit(ComparisonLoading());

    final result = await _repository.getComparison(
      breed1,
      breed2,
    );

    switch (result) {
      case Success(value: final report):
        await _analyticsService.logComparisonReportGenerated(
          breedA: breed1,
          breedB: breed2,
        );

        emit(
          ComparisonSuccess(
            report: report,
          ),
        );

        await _reviewService.recordPositiveAction();
      case Failure(error: final failure):
        if (failure is QuotaFailure) {
          emit(const ComparisonPremiumRequired());
        } else if (failure is AuthFailure) {
          emit(const ComparisonAccountRequired());
          emit(ComparisonFailure(message: failure.message));
        } else {
          emit(ComparisonFailure(message: failure.message));
        }
    }
  }

  Future<void> generateComparisonWithRetry(
    String breed1,
    String breed2,
  ) async {
    emit(ComparisonLoading());

    const maxAttempts = 5;
    const retryDelays = [2, 4, 8, 15];

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(seconds: retryDelays[attempt - 1]));
      }

      final result = await _repository.getComparison(
        breed1,
        breed2,
      );

      switch (result) {
        case Success(value: final report):
          await _analyticsService.logComparisonReportGenerated(
            breedA: breed1,
            breedB: breed2,
          );

          emit(
            ComparisonSuccess(
              report: report,
            ),
          );

          await _reviewService.recordPositiveAction();

          return;
        case Failure(error: final failure):
          if (failure is QuotaFailure) {
            continue;
          } else if (failure is AuthFailure) {
            emit(const ComparisonAccountRequired());
            emit(
              ComparisonFailure(
                message: failure.message,
              ),
            );

            return;
          } else {
            emit(
              ComparisonFailure(
                message: failure.message,
              ),
            );

            return;
          }
      }
    }
  }

  Future<void> checkAvailability(String breed1, String breed2) async {
    try {
      final report = await _repository.getUnlockedReport(breed1, breed2);

      if (report != null) {
        emit(ComparisonAvailable(report: report));
      }
    } on Exception catch (_) {}
  }

  void showUnlockedReport() {
    if (state is ComparisonAvailable) {
      final report = (state as ComparisonAvailable).report;
      emit(ComparisonSuccess(report: report));
    }
  }
}
