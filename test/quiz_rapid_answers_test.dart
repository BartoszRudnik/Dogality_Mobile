import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:dogality/features/quiz/presentation/widgets/option_button.dart';
import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../tool/duo/fixtures.dart';

class _Results extends Cubit<ResultsState> implements ResultsCubit {
  _Results() : super(ResultsInitial());

  int calculations = 0;
  Map<String, Object>? answers;

  @override
  Future<void> calculateResults(
    Map<String, Object> userAnswers, {
    Duration minimumLoadingDuration = Duration.zero,
  }) async {
    calculations++;
    answers = {...userAnswers};
    emit(ResultsError('test result'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late QuizCubit quiz;
  late LocaleCubit locale;

  setUp(() {
    HydratedBloc.storage = CaptureStorage();
    quiz = QuizCubit(totalQuestions: 13, analyticsService: CaptureAnalytics());
    locale = LocaleCubit();
  });
  tearDown(() async {
    await quiz.close();
    await locale.close();
  });

  Future<void> mount(WidgetTester tester, {bool reduceMotion = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: quiz),
          BlocProvider.value(value: locale),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: const QuizScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder option(int index) => find
      .descendant(
        of: find.widgetWithText(
          QuestionCard,
          quizQuestions[index]['title'] as String,
        ),
        matching: find.byType(OptionButton),
      )
      .first;

  testWidgets(
    'rapidly tapping the emerging card cannot desynchronize the quiz',
    (tester) async {
      await mount(tester);
      await tester.tap(option(0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // The next card is exposed before the outgoing swipe completes.
      await tester.tap(option(1), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(quiz.state.currentIndex, 1);
      expect(quiz.state.userAnswers.keys, [quizQuestions[0]['id']]);
      expect(option(1).hitTestable(), findsOneWidget);
      await tester.tap(option(1));
      await tester.pumpAndSettle();
      expect(quiz.state.currentIndex, 2);
      expect(option(2).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'previous question during a swipe cannot strand an unanswerable card',
    (tester) async {
      await mount(tester);
      await tester.tap(option(0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Previous question'));
      await tester.pumpAndSettle();

      expect(quiz.state.currentIndex, 1);
      expect(option(1).hitTestable(), findsOneWidget);
      await tester.tap(option(1));
      await tester.pumpAndSettle();
      expect(quiz.state.currentIndex, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('queued duplicate taps save only one answer before rebuilding', (
    tester,
  ) async {
    await mount(tester);
    final staleButton = tester.widget<OptionButton>(option(0));
    for (var tap = 0; tap < 10; tap++) {
      staleButton.onTap();
    }
    await tester.pumpAndSettle();
    expect(quiz.state.currentIndex, 1);
    expect(quiz.state.userAnswers, hasLength(1));
    staleButton.onTap();
    await tester.pumpAndSettle();
    expect(quiz.state.currentIndex, 1);
    await tester.tap(option(1));
    await tester.pumpAndSettle();
    expect(quiz.state.currentIndex, 2);
    expect(quiz.state.userAnswers, hasLength(2));
  });

  testWidgets('resizing during an answer keeps the next question responsive', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(option(0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    tester.view.physicalSize = const Size(951, 669);
    await tester.pumpAndSettle();
    expect(quiz.state.currentIndex, 1);
    expect(option(1).hitTestable(), findsOneWidget);
    await tester.tap(option(1));
    await tester.pumpAndSettle();
    expect(quiz.state.currentIndex, 2);
  });

  testWidgets('bursts through all questions complete exactly once', (
    tester,
  ) async {
    final results = <_Results>[];
    sl.registerFactory<ResultsCubit>(() {
      final cubit = _Results();
      results.add(cubit);
      return cubit;
    });
    addTearDown(() => sl.unregister<ResultsCubit>());
    // Suppress looping mascot animations; CardSwiper still runs its real 200 ms
    // transition, which is the timing under test.
    await mount(tester, reduceMotion: true);
    final expected = <String, Object>{};
    for (var index = 0; index < quizQuestions.length; index++) {
      final selected = tester.widget<OptionButton>(option(index));
      expected[quizQuestions[index]['id'] as String] = selected.option.value;
      await tester.tap(option(index));
      // Also cover events queued before the rebuilding pointer barrier.
      selected.onTap();
      selected.onTap();
      await tester.pump();
      if (index < quizQuestions.length - 1) {
        await tester.pump(const Duration(milliseconds: 150));
        await tester.tap(option(index + 1), warnIfMissed: false);
        await tester.pumpAndSettle();
      } else {
        // The result error mascot intentionally keeps animating. Advance route
        // entrance frames without waiting for that idle animation to stop.
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    }
    expect(results, hasLength(1));
    expect(results.single.calculations, 1);
    expect(results.single.answers, expected);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
