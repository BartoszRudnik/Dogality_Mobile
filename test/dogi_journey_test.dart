import 'dart:async';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_empty_view.dart';
import 'package:dogality/features/onboarding/presentation/helpers/onboarding_item.dart';
import 'package:dogality/features/onboarding/presentation/widget/onboarding_page_content.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/page/scanning_rade_page.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _Analytics extends Mock implements AnalyticsService {}

class _Storage implements Storage {
  final _values = <String, dynamic>{};
  @override
  dynamic read(String key) => _values[key];
  @override
  Future<void> write(String key, dynamic value) async => _values[key] = value;
  @override
  Future<void> delete(String key) async => _values.remove(key);
  @override
  Future<void> clear() async => _values.clear();
  @override
  Future<void> close() async {}
}

void main() {
  setUp(() => HydratedBloc.storage = _Storage());

  test('quiz completes immediately even if analytics is unavailable', () async {
    final analytics = _Analytics();
    final pending = Completer<void>();
    when(analytics.logQuizStarted).thenAnswer((_) => pending.future);
    when(
      () => analytics.logQuestionAnswered(questionId: any(named: 'questionId')),
    ).thenAnswer((_) => Future<void>.error(Exception('offline')));
    when(
      () => analytics.logMascotJourney(
        event: any(named: 'event'),
        source: any(named: 'source'),
        answeredCount: any(named: 'answeredCount'),
        totalQuestions: any(named: 'totalQuestions'),
      ),
    ).thenAnswer((_) => Future<void>.error(Exception('offline')));
    final cubit = QuizCubit(totalQuestions: 2, analyticsService: analytics);
    await cubit.selectAnswer(questionId: 'living_space', answer: 1);
    expect(cubit.state.currentIndex, 1);
    await cubit.selectAnswer(questionId: 'activity_level', answer: 5);
    expect(cubit.state.status, QuizStatus.completed);
    expect(cubit.state.userAnswers.length, 2);
    pending.complete();
    await cubit.close();
  });

  test('old decorative loading checkpoints resume safely', () async {
    final cubit = QuizCubit(totalQuestions: 13, analyticsService: _Analytics());
    final restored = cubit.fromJson({
      'currentIndex': 12,
      'userAnswers': {'living_space': 1},
      'statusIndex': QuizStatus.analyzing.index,
    });
    expect(restored!.status, QuizStatus.inProgress);
    expect(restored.currentIndex, 12);
    expect(restored.userAnswers, {'living_space': 1});
    await cubit.close();
  });

  for (final locale in ['en', 'es', 'fr', 'de', 'pl']) {
    testWidgets(
      'Dogi journey screens fit small $locale screens and large text',
      (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        for (final screen in [
          const SizedBox(
            height: 360,
            child: OnboardingPageContent(
              item: OnboardingItem(
                title: 'Dogality',
                description: '',
                imageUrl: '',
              ),
            ),
          ),
          const ScanningRadarPage(preferences: ['Apartment', 'High energy']),
          MyDogsEmptyView(isSaving: false, onAddDog: () {}),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(1.6),
                    disableAnimations: true,
                  ),
                  child: Scaffold(body: screen),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));
          expect(find.byType(Dogi), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  }
}
