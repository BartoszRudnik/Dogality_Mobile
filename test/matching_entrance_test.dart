import 'dart:async';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/quiz/presentation/page/scanning_rade_page.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/results/presentation/page/results_page.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Calculate extends Mock implements CalculateMatchUseCase {}

class _Analytics extends Mock implements AnalyticsService {}

class _History extends Mock implements QuizSessionHistoryRepository {}

class _Review extends Mock implements ReviewService {}

void main() {
  late _Calculate calculate;
  const answers = {'living_space': 1};
  setUp(() {
    calculate = _Calculate();
    final analytics = _Analytics();
    when(() => calculate(userAnswers: answers)).thenAnswer((_) async => []);
    when(
      () => analytics.logMascotJourney(
        event: any(named: 'event'),
        source: any(named: 'source'),
      ),
    ).thenAnswer((_) async {});
    sl.registerFactory<ResultsCubit>(
      () => ResultsCubit(
        calculateMatchUseCase: calculate,
        analyticsService: analytics,
        quizSessionHistoryRepository: _History(),
        reviewService: _Review(),
      ),
    );
  });
  tearDown(() => sl.unregister<ResultsCubit>());

  Future<void> open(WidgetTester tester, {bool reduceMotion = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ResultsPage(userAnswers: answers),
                ),
              ),
              child: const Text('Calculate'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculate'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('fast cached matching still paints Dogi during route entrance', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(ScanningRadarPage), findsOneWidget);
    verifyNever(() => calculate(userAnswers: answers));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ScanningRadarPage), findsOneWidget);
    verifyNever(() => calculate(userAnswers: answers));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    verify(() => calculate(userAnswers: answers)).called(1);
    expect(find.byType(ScanningRadarPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1999));
    expect(find.byType(ScanningRadarPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(ScanningRadarPage), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'reduced motion starts work immediately and keeps readable feedback',
    (
      tester,
    ) async {
      await open(tester, reduceMotion: true);
      expect(find.byType(ScanningRadarPage), findsOneWidget);
      verify(() => calculate(userAnswers: answers)).called(1);
      await tester.pump(const Duration(milliseconds: 1999));
      expect(find.byType(ScanningRadarPage), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byType(ScanningRadarPage), findsNothing);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'leaving during entrance does not start an abandoned calculation',
    (tester) async {
      await open(tester);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      verifyNever(() => calculate(userAnswers: answers));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('slow matching adds no extra delay after calculation finishes', (
    tester,
  ) async {
    final pending = Completer<List<MatchResult>>();
    when(
      () => calculate(userAnswers: answers),
    ).thenAnswer((_) => pending.future);
    await open(tester, reduceMotion: true);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(ScanningRadarPage), findsOneWidget);
    pending.complete([]);
    await tester.pump();
    expect(find.byType(ScanningRadarPage), findsNothing);
    verify(() => calculate(userAnswers: answers)).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('retry also shows feedback for at least two seconds', (
    tester,
  ) async {
    await open(tester, reduceMotion: true);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(ScanningRadarPage), findsNothing);
    final strings = AppLocalizations.of(
      tester.element(find.byType(ResultsPage)),
    );
    await tester.tap(find.text(strings.tryAgain));
    await tester.pump();
    expect(find.byType(ScanningRadarPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1999));
    expect(find.byType(ScanningRadarPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(ScanningRadarPage), findsNothing);
    verify(() => calculate(userAnswers: answers)).called(2);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'leaving during the minimum hold cancels the presentation timer',
    (
      tester,
    ) async {
      await open(tester, reduceMotion: true);
      expect(find.byType(ScanningRadarPage), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(ResultsPage), findsNothing);
      verify(() => calculate(userAnswers: answers)).called(1);
      expect(tester.takeException(), isNull);
    },
  );
}
