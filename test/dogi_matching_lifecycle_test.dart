import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/quiz/data/models/breed_model.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Calculate extends Mock implements CalculateMatchUseCase {}

class _Analytics extends Mock implements AnalyticsService {}

class _History extends Mock implements QuizSessionHistoryRepository {}

class _Review extends Mock implements ReviewService {}

class _Session extends Fake implements QuizSession {}

void main() {
  late _Calculate calculate;
  late _Analytics analytics;
  late _History history;
  late _Review review;
  final source =
      jsonDecode(File('assets/json/breeds_data.json').readAsStringSync())
          as List<dynamic>;
  final results = [
    MatchResult(
      breed: BreedModel.fromJson(source.first as Map<String, dynamic>),
      matchPercentage: 90,
    ),
  ];
  setUpAll(() => registerFallbackValue(_Session()));
  setUp(() {
    calculate = _Calculate();
    analytics = _Analytics();
    history = _History();
    review = _Review();
    when(
      () => analytics.logMascotJourney(
        event: any(named: 'event'),
        source: any(named: 'source'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => analytics.logQuizCompleted(breedId: any(named: 'breedId')),
    ).thenAnswer((_) async {});
    when(() => history.saveSession(any())).thenAnswer((_) async {});
    when(review.recordPositiveAction).thenAnswer((_) async {});
  });
  ResultsCubit createCubit() => ResultsCubit(
    calculateMatchUseCase: calculate,
    analyticsService: analytics,
    quizSessionHistoryRepository: history,
    reviewService: review,
  );
  const answers = {'living_space': 1};

  test(
    'matching starts real work immediately and prevents duplicate calculation',
    () async {
      final pending = Completer<List<MatchResult>>();
      when(
        () => calculate(userAnswers: answers),
      ).thenAnswer((_) => pending.future);
      final cubit = createCubit();
      final operation = cubit.calculateResults(answers);
      expect(cubit.state, isA<ResultsLoading>());
      await cubit.calculateResults(answers);
      verify(
        () => analytics.logMascotJourney(
          event: 'match_generation_started',
          source: 'solo_quiz',
        ),
      ).called(1);
      pending.complete(results);
      await operation;
      expect(cubit.state, isA<ResultsLoaded>());
      verify(
        () => analytics.logMascotJourney(
          event: 'match_generation_completed',
          source: 'solo_quiz',
        ),
      ).called(1);
      verify(() => history.saveSession(any())).called(1);
      await cubit.close();
    },
  );

  testWidgets(
    'fast successful results wait for the minimum presentation time',
    (
      tester,
    ) async {
      when(
        () => calculate(userAnswers: answers),
      ).thenAnswer((_) async => results);
      final cubit = createCubit();
      final operation = cubit.calculateResults(
        answers,
        minimumLoadingDuration: const Duration(seconds: 2),
      );
      await tester.pump();
      expect(cubit.state, isA<ResultsLoading>());
      verify(() => calculate(userAnswers: answers)).called(1);
      // Real completion and history are not delayed by the presentation hold.
      verify(() => history.saveSession(any())).called(1);
      verify(
        () => analytics.logMascotJourney(
          event: 'match_generation_completed',
          source: 'solo_quiz',
        ),
      ).called(1);
      verifyNever(review.recordPositiveAction);
      await tester.pump(const Duration(milliseconds: 1999));
      expect(cubit.state, isA<ResultsLoading>());
      await tester.pump(const Duration(milliseconds: 1));
      await operation;
      expect(cubit.state, isA<ResultsLoaded>());
      verify(review.recordPositiveAction).called(1);
      await cubit.close();
    },
  );

  testWidgets(
    'closing during the minimum hold cancels it without late reveal',
    (
      tester,
    ) async {
      when(
        () => calculate(userAnswers: answers),
      ).thenAnswer((_) async => results);
      final cubit = createCubit();
      final operation = cubit.calculateResults(
        answers,
        minimumLoadingDuration: const Duration(seconds: 2),
      );
      await tester.pump();
      expect(cubit.state, isA<ResultsLoading>());
      await cubit.close();
      // Completes without having to advance the two-second clock.
      await operation;
      verifyNever(review.recordPositiveAction);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    },
  );

  test('recoverable failure can retry with the same answers', () async {
    var calls = 0;
    when(() => calculate(userAnswers: answers)).thenAnswer((_) async {
      if (calls++ == 0) throw Exception('offline');
      return results;
    });
    final cubit = createCubit();
    await cubit.calculateResults(answers);
    expect(cubit.state, isA<ResultsError>());
    await cubit.calculateResults(answers);
    expect((cubit.state as ResultsLoaded).userAnswers, answers);
    verify(
      () => analytics.logMascotJourney(
        event: 'match_generation_completed',
        source: 'solo_quiz',
      ),
    ).called(1);
    await cubit.close();
  });

  test(
    'leaving during matching never emits a late result into a closed cubit',
    () async {
      final pending = Completer<List<MatchResult>>();
      when(
        () => calculate(userAnswers: answers),
      ).thenAnswer((_) => pending.future);
      final cubit = createCubit();
      final operation = cubit.calculateResults(answers);
      await cubit.close();
      pending.complete(results);
      await operation;
      verifyNever(() => history.saveSession(any()));
    },
  );
}
