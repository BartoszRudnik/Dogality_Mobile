import 'dart:async';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:dogality/features/dog_training/presentation/cubit/training_session_cubit.dart';
import 'package:dogality/features/dog_training/presentation/screen/training_session_screen.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_level.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Analytics extends Mock implements AnalyticsService {}

const _session = TrainingSession(
  id: 'stable-session',
  day: 1,
  title: 'Check in',
  tip: '',
  steps: ['Reward a calm check-in.'],
);
const _result = SessionCompletionResult(
  xpGained: 20,
  newStreak: 1,
  newXp: 20,
  newLevel: DogLevel.pup,
  leveledUp: false,
);

void main() {
  TrainingSessionCubit create(
    Future<SessionCompletionResult> Function(String, String, String) complete,
  ) {
    final analytics = _Analytics();
    when(
      () => analytics.logTrainingSessionCompleted(
        sessionId: any(named: 'sessionId'),
        title: any(named: 'title'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) => Completer<void>().future);
    return TrainingSessionCubit(
      session: _session,
      onComplete: complete,
      analyticsService: analytics,
    );
  }

  test(
    'pending save is immediate, duplicate taps and analytics cannot block success',
    () async {
      final pending = Completer<SessionCompletionResult>();
      var calls = 0;
      final cubit = create((_, _, _) {
        calls++;
        return pending.future;
      });
      final save = cubit.finish('recall', 'plan');
      expect(cubit.state.isCompleting, isTrue);
      await cubit.finish('recall', 'plan');
      expect(calls, 1);
      pending.complete(_result);
      await save;
      expect(cubit.state.isCompleted, isTrue);
      expect(cubit.state.isCompleting, isFalse);
      expect(cubit.state.lastCompletion, _result);
      await cubit.finish('recall', 'plan');
      expect(calls, 1);
      await cubit.close();
    },
  );

  test('failed save clears pending state and permits retry', () async {
    var calls = 0;
    final cubit = create((_, _, _) async {
      if (calls++ == 0) throw Exception('offline');
      return _result;
    });
    await cubit.finish('recall', 'plan');
    expect(cubit.state.isCompleting, isFalse);
    expect(cubit.state.errorMessage, isNotNull);
    await cubit.finish('recall', 'plan');
    expect(cubit.state.errorMessage, isNull);
    expect(cubit.state.isCompleted, isTrue);
    await cubit.close();
  });

  test('leaving during save cannot emit into a closed cubit', () async {
    final pending = Completer<SessionCompletionResult>();
    final cubit = create((_, _, _) => pending.future);
    final save = cubit.finish('recall', 'plan');
    await cubit.close();
    pending.complete(_result);
    await save;
  });

  for (final locale in ['en', 'es', 'fr', 'de', 'pl']) {
    testWidgets(
      'save feedback and localized retry fit narrow $locale/large text',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final pending = Completer<SessionCompletionResult>();
        final cubit = create((_, _, _) => pending.future);
        addTearDown(cubit.close);
        final strings = lookupAppLocalizations(Locale(locale));
        await tester.pumpWidget(
          BlocProvider.value(
            value: cubit,
            child: MaterialApp(
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.6)),
                child: child!,
              ),
              home: TrainingSessionScreen(
                title: 'Recall',
                session: _session,
                planCategory: 'recall',
                planId: 'plan',
                isFree: true,
                dog: DogProfile(
                  id: 'dog',
                  userId: 'owner',
                  breedId: 'mixed',
                  breedName: 'Mixed',
                  name: 'Luna',
                  createdAt: DateTime(2026),
                  breedImageEndpointUrl: '',
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.text(strings.trainingCompleteSession));
        await tester.pump();
        expect(find.text(strings.trainingSavingProgress), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        final savingButton = tester.widget<ElevatedButton>(
          find.byType(ElevatedButton),
        );
        expect(savingButton.onPressed, isNull);
        expect(
          savingButton.style!.backgroundColor!.resolve({WidgetState.disabled}),
          AppColors.primary,
        );
        expect(tester.takeException(), isNull);
        pending.completeError(Exception('offline'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text(strings.trainingSaveFailed), findsOneWidget);
        expect(
          tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
          isNotNull,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
