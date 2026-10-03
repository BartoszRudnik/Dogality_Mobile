import 'dart:async';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/domain/services/matching_engine.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

part 'results_state.dart';

class ResultsCubit extends Cubit<ResultsState> {
  ResultsCubit({
    required CalculateMatchUseCase calculateMatchUseCase,
    required AnalyticsService analyticsService,
    required QuizSessionHistoryRepository quizSessionHistoryRepository,
    required ReviewService reviewService,
  }) : _reviewService = reviewService,
       _quizSessionHistoryRepository = quizSessionHistoryRepository,
       _analyticsService = analyticsService,
       _calculateMatchUseCase = calculateMatchUseCase,
       super(ResultsInitial());

  final CalculateMatchUseCase _calculateMatchUseCase;
  final AnalyticsService _analyticsService;
  final QuizSessionHistoryRepository _quizSessionHistoryRepository;
  final ReviewService _reviewService;
  Timer? _minimumLoadingTimer;
  Completer<void>? _minimumLoadingCompleter;

  Future<void> logReportPreviewViewed({
    required String breedId,
    required int matchPercentage,
  }) {
    return _analyticsService.logReportPreviewViewed(
      breedId: breedId,
      matchPercentage: matchPercentage,
    );
  }

  Future<void> logResultsViewed({
    required String breedId,
    required int matchPercentage,
  }) {
    return _analyticsService.logResultsViewed(
      breedId: breedId,
      matchPercentage: matchPercentage,
    );
  }

  Future<void> logFamilyQuizPromotionTapped() {
    return _analyticsService.logFamilyQuizPromotionTapped(
      source: 'solo_results',
    );
  }

  Future<void> logTopMatchesComparisonTapped({
    required String breedA,
    required String breedB,
  }) {
    return _analyticsService.logComparisonStarted(
      breedA: breedA,
      breedB: breedB,
      source: 'quiz_results',
    );
  }

  Future<void> calculateResults(
    Map<String, Object> userAnswers, {
    Duration minimumLoadingDuration = Duration.zero,
  }) async {
    if (isClosed || state is ResultsLoading) return;
    emit(ResultsLoading());
    final minimumLoading = _waitForMinimumLoading(minimumLoadingDuration);
    _analyticsService
        .logMascotJourney(
          event: 'match_generation_started',
          source: 'solo_quiz',
        )
        .ignore();

    try {
      final results = await _calculateMatchUseCase(userAnswers: userAnswers);
      if (isClosed) return;
      _analyticsService
          .logMascotJourney(
            event: 'match_generation_completed',
            source: 'solo_quiz',
          )
          .ignore();

      if (results.isEmpty) {
        await minimumLoading;
        if (isClosed) return;
        emit(
          ResultsError(
            "We couldn't find a perfect match based on your strict criteria. Try relaxing some filters.",
          ),
        );
      } else {
        _analyticsService
            .logQuizCompleted(
              breedId: results.first.breed.id,
            )
            .ignore();

        final session = QuizSession(
          id: const Uuid().v4(),
          completedAt: DateTime.now(),
          scoringVersion: MatchingEngine.scoringVersion,
          userAnswers: Map<String, Object>.unmodifiable(userAnswers),
          matches: results
              .asMap()
              .entries
              .map((entry) {
                final index = entry.key;
                final breedMatch = entry.value;

                return QuizMatch(
                  breed: breedMatch.breed,
                  percentage: breedMatch.matchPercentage,
                  rank: index + 1,
                  matchReasons: breedMatch.matchReasons,
                  warnings: breedMatch.warnings,
                );
              })
              .take(10)
              .toList(),
        );

        _quizSessionHistoryRepository.saveSession(session).ignore();

        await minimumLoading;
        if (isClosed) return;
        emit(
          ResultsLoaded(
            matches: results,
            userAnswers: Map<String, Object>.unmodifiable(userAnswers),
          ),
        );

        await _reviewService.recordPositiveAction();
      }
    } on Exception catch (e) {
      await minimumLoading;
      if (isClosed) return;
      emit(ResultsError('Something went wrong: $e'));
    }
  }

  /// Minimum presentation time runs alongside calculation, never before it.
  Future<void> _waitForMinimumLoading(Duration duration) {
    if (duration <= Duration.zero) return Future<void>.value();
    final completer = Completer<void>();
    _minimumLoadingCompleter = completer;
    _minimumLoadingTimer = Timer(duration, () {
      _minimumLoadingTimer = null;
      _minimumLoadingCompleter = null;
      completer.complete();
    });
    return completer.future;
  }

  @override
  Future<void> close() {
    _minimumLoadingTimer?.cancel();
    _minimumLoadingTimer = null;
    _minimumLoadingCompleter?.complete();
    _minimumLoadingCompleter = null;
    return super.close();
  }
}
