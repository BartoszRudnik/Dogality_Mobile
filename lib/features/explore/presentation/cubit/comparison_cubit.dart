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
    String breed2, {
    required String analyticsSource,
    String? breed1Id,
    String? breed2Id,
  }) async {
    emit(const ComparisonLoading());
    await _requestComparison(
      breed1: breed1,
      breed2: breed2,
      breed1Id: breed1Id,
      breed2Id: breed2Id,
      attempt: 1,
      analyticsSource: analyticsSource,
      showPaywallOnQuota: true,
    );
  }

  Future<void> generateComparisonWithRetry(
    String breed1,
    String breed2, {
    required String analyticsSource,
    String? breed1Id,
    String? breed2Id,
  }) async {
    emit(const ComparisonLoading(isPostPurchase: true));

    const maxAttempts = 5;
    const retryDelays = [2, 4, 8, 15];

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(seconds: retryDelays[attempt - 1]));
      }

      final shouldRetry = await _requestComparison(
        breed1: breed1,
        breed2: breed2,
        breed1Id: breed1Id,
        breed2Id: breed2Id,
        attempt: attempt + 1,
        analyticsSource: analyticsSource,
        showPaywallOnQuota: false,
      );
      if (!shouldRetry) return;
    }

    emit(
      const ComparisonFailure(
        message:
            'We could not confirm your credits yet. Please try opening the comparison again.',
      ),
    );
  }

  Future<bool> _requestComparison({
    required String breed1,
    required String breed2,
    required int attempt,
    required String analyticsSource,
    required bool showPaywallOnQuota,
    String? breed1Id,
    String? breed2Id,
  }) async {
    await _analyticsService.logComparisonReportGenerationStarted(
      breedA: breed1,
      breedB: breed2,
      attempt: attempt,
      source: analyticsSource,
    );

    final result = await _repository.getComparison(
      breed1,
      breed2,
      breed1Id: breed1Id,
      breed2Id: breed2Id,
    );

    switch (result) {
      case Success(value: final report):
        if (report.source == 'gemini') {
          await _analyticsService.logComparisonReportGenerationCompleted(
            breedA: breed1,
            breedB: breed2,
            attempt: attempt,
            source: analyticsSource,
          );
          await _reviewService.recordPositiveAction();
        } else {
          await _analyticsService.logComparisonReportCacheOpened(
            breedA: breed1,
            breedB: breed2,
            source: analyticsSource,
            cacheSource: report.source,
          );
        }

        emit(ComparisonSuccess(report: report));
        return false;
      case Failure(error: final failure):
        await _analyticsService.logComparisonReportGenerationFailed(
          breedA: breed1,
          breedB: breed2,
          attempt: attempt,
          errorCode: _analyticsErrorCode(failure),
          source: analyticsSource,
        );

        if (failure is QuotaFailure) {
          if (showPaywallOnQuota) emit(const ComparisonPremiumRequired());
          return true;
        }
        if (failure is AuthFailure) {
          emit(const ComparisonAccountRequired());
          return false;
        }

        emit(ComparisonFailure(message: failure.message));
        return false;
    }
  }

  Future<void> checkAvailability(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  }) async {
    try {
      final report = await _repository.getUnlockedReport(
        breed1,
        breed2,
        breed1Id: breed1Id,
        breed2Id: breed2Id,
      );

      if (report != null) {
        emit(ComparisonAvailable(report: report));
      }
    } on Exception catch (error) {
      emit(ComparisonFailure(message: error.toString()));
    }
  }

  Future<void> logReportCtaTapped({
    required String breed1,
    required String breed2,
    required String analyticsSource,
  }) {
    return _analyticsService.logComparisonReportCtaTapped(
      breedA: breed1,
      breedB: breed2,
      source: analyticsSource,
    );
  }

  Future<void> logReportViewed({
    required String breed1,
    required String breed2,
    required String analyticsSource,
    required String reportSource,
  }) {
    return _analyticsService.logComparisonReportViewed(
      breedA: breed1,
      breedB: breed2,
      source: '$analyticsSource:$reportSource',
    );
  }

  Future<void> logAccountRequired({required String analyticsSource}) {
    return _analyticsService.logAccountRequiredShown(source: analyticsSource);
  }

  Future<void> showUnlockedReport({
    required String breed1,
    required String breed2,
    required String analyticsSource,
  }) async {
    final state = this.state;
    if (state is! ComparisonAvailable) return;

    await _analyticsService.logComparisonReportCacheOpened(
      breedA: breed1,
      breedB: breed2,
      source: analyticsSource,
      cacheSource: state.report.source,
    );
    emit(ComparisonSuccess(report: state.report));
  }

  void reset() => emit(ComparisonInitial());

  String _analyticsErrorCode(AppFailure failure) {
    return switch (failure) {
      QuotaFailure() => 'quota_exhausted',
      AuthFailure() => 'unauthenticated',
      NetworkFailure() => 'network_unavailable',
      ServerFailure() => 'server_error',
      _ => 'unknown',
    };
  }
}
