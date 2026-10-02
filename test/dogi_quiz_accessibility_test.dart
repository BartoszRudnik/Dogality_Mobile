import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:dogality/features/quiz/presentation/widgets/option_button.dart';
import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class _Analytics extends Fake implements AnalyticsService {
  @override
  Future<void> logQuizStarted() async {}
  @override
  Future<void> logQuestionAnswered({required String questionId}) async {}
  @override
  Future<void> logQuizQuestionViewed({
    required String questionId,
    required int questionNumber,
  }) async {}
  @override
  Future<void> logMascotJourney({
    required String event,
    required String source,
    int? answeredCount,
    int? totalQuestions,
  }) async {}
}

class _History extends Fake implements QuizSessionHistoryRepository {}

class _Review extends Fake implements ReviewService {}

class _Calculate extends Fake implements CalculateMatchUseCase {
  Map<String, Object>? captured;
  @override
  Future<List<MatchResult>> call({
    required Map<String, Object> userAnswers,
  }) async {
    captured = {...userAnswers};
    return [];
  }
}

class _Storage implements Storage {
  final values = <String, dynamic>{};
  @override
  dynamic read(String key) => values[key];
  @override
  Future<void> write(String key, dynamic value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
  @override
  Future<void> clear() async => values.clear();
  @override
  Future<void> close() async {}
}

void main() {
  for (final locale in ['en', 'es', 'fr', 'de', 'pl']) {
    testWidgets(
      'all thirteen answers remain selectable at 320 px/$locale/large text',
      (tester) async {
        HydratedBloc.storage = _Storage();
        rootBundle.evict('assets/i18n/quiz/$locale.json');
        final questions = await loadLocalizedQuizQuestions(locale);
        final localeCubit = LocaleCubit()
          ..selectLocale(AppLocale.fromLanguageCode(locale)!);
        final quiz = QuizCubit(
          totalQuestions: 13,
          analyticsService: _Analytics(),
        );
        final calculate = _Calculate();
        sl.registerFactory<ResultsCubit>(
          () => ResultsCubit(
            calculateMatchUseCase: calculate,
            analyticsService: _Analytics(),
            quizSessionHistoryRepository: _History(),
            reviewService: _Review(),
          ),
        );
        addTearDown(() => sl.unregister<ResultsCubit>());
        addTearDown(localeCubit.close);
        addTearDown(quiz.close);
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: localeCubit),
              BlocProvider.value(value: quiz),
            ],
            child: MaterialApp(
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.6),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: const QuizScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final expected = <String, Object>{};
        for (var index = 0; index < questions.length; index++) {
          final question = questions[index];
          final card = find.widgetWithText(
            QuestionCard,
            question['title'] as String,
          );
          final option = find
              .descendant(of: card, matching: find.byType(OptionButton))
              .last;
          await tester.ensureVisible(option);
          await tester.pumpAndSettle();
          expect(option.hitTestable(), findsOneWidget);
          await tester.tap(option);
          await tester.pumpAndSettle();
          expected[question['id'] as String] =
              ((question['options'] as List).last
                      as Map<String, dynamic>)['value']
                  as Object;
          if (index == 0) {
            await tester.tap(
              find.text(
                AppLocalizations.of(
                  tester.element(find.byType(QuizScreen)),
                ).quizPreviousQuestion,
              ),
            );
            await tester.pumpAndSettle();
            expect(quiz.state.currentIndex, 0);
            final backOption = find
                .descendant(
                  of: find.widgetWithText(
                    QuestionCard,
                    questions.first['title'] as String,
                  ),
                  matching: find.byType(OptionButton),
                )
                .last;
            await tester.ensureVisible(backOption);
            await tester.pumpAndSettle();
            await tester.tap(backOption);
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull);
        }
        expect(calculate.captured, expected);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('resumed quiz can return to the actual previous card', (
    tester,
  ) async {
    final storage = _Storage();
    storage.values['QuizCubit'] = {
      'currentIndex': 4,
      'userAnswers': {'living_space': 1},
      'statusIndex': QuizStatus.inProgress.index,
    };
    HydratedBloc.storage = storage;
    final locale = LocaleCubit();
    final quiz = QuizCubit(totalQuestions: 13, analyticsService: _Analytics());
    addTearDown(locale.close);
    addTearDown(quiz.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: locale),
          BlocProvider.value(value: quiz),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuizScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(quiz.state.currentIndex, 4);
    await tester.tap(find.text('Previous question'));
    await tester.pumpAndSettle();
    expect(quiz.state.currentIndex, 3);
    final option = find
        .descendant(
          of: find.widgetWithText(
            QuestionCard,
            quizQuestions[3]['title'] as String,
          ),
          matching: find.byType(OptionButton),
        )
        .first;
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    expect(option.hitTestable(), findsOneWidget);
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(quiz.state.userAnswers['experience'], 1);
    expect(tester.takeException(), isNull);
  });
}
