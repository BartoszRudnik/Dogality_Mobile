import 'dart:async';

import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/history/domain/repositories/breeds_history_repository.dart';
import 'package:dogality/features/history/presentation/cubit/breeds_history_cubit.dart';
import 'package:dogality/features/history/presentation/widgets/saved_breed_list.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/screen/quiz_session_history_screen.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _BreedsHistoryRepository extends Mock
    implements BreedsHistoryRepository {}

class _QuizHistoryRepository extends Mock
    implements QuizSessionHistoryRepository {}

void main() {
  test('saved breeds do not resubscribe if closed during a retry', () async {
    final repository = _BreedsHistoryRepository();
    final cancellation = Completer<void>();
    final stream = StreamController<List<QuizResult>>(
      onCancel: () => cancellation.future,
    );
    addTearDown(stream.close);
    when(repository.watchHistory).thenAnswer((_) => stream.stream);
    final cubit = BreedsHistoryCubit(repository: repository);

    final retry = cubit.retry();
    final duplicate = cubit.retry();
    final close = cubit.close();
    cancellation.complete();
    await Future.wait([retry, duplicate, close]);
    expect(cubit.isClosed, isTrue);
    expect(stream.hasListener, isFalse);
    verify(repository.watchHistory).called(1);
  });

  test('quiz history does not resubscribe if closed during a retry', () async {
    final repository = _QuizHistoryRepository();
    final cancellation = Completer<void>();
    final stream = StreamController<List<QuizSession>>(
      onCancel: () => cancellation.future,
    );
    addTearDown(stream.close);
    when(repository.watchHistory).thenAnswer((_) => stream.stream);
    final cubit = QuizSessionHistoryCubit(repository: repository);

    final retry = cubit.retry();
    final duplicate = cubit.retry();
    final close = cubit.close();
    cancellation.complete();
    await Future.wait([retry, duplicate, close]);
    expect(cubit.isClosed, isTrue);
    expect(stream.hasListener, isFalse);
    verify(repository.watchHistory).called(1);
  });

  testWidgets('saved breeds leave loading on error and retry the read', (
    tester,
  ) async {
    final repository = _BreedsHistoryRepository();
    final first = StreamController<List<QuizResult>>.broadcast();
    final second = StreamController<List<QuizResult>>.broadcast();
    addTearDown(first.close);
    addTearDown(second.close);
    var subscriptions = 0;
    when(repository.watchHistory).thenAnswer(
      (_) => ++subscriptions == 1 ? first.stream : second.stream,
    );
    final cubit = BreedsHistoryCubit(repository: repository);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      _app(
        BlocProvider.value(
          value: cubit,
          child: SavedBreedsList(onItemTapped: (_) {}),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    first.addError(StateError('local database unavailable'));
    await tester.pumpAndSettle();
    expect(cubit.state, isA<BreedsHistoryError>());
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Spróbuj ponownie'), findsOneWidget);

    await tester.runAsync(() async {
      final loading = cubit.stream.firstWhere(
        (state) => state is BreedsHistoryLoading,
      );
      await tester.tap(find.text('Spróbuj ponownie'));
      await loading;
    });
    await tester.pump();
    expect(first.hasListener, isFalse);
    expect(subscriptions, 2);
    expect(cubit.state, isA<BreedsHistoryLoading>());
    second.add([]);
    await tester.pump();
    expect(cubit.state, isA<BreedsHistoryEmpty>());
    verifyNever(repository.clearAll);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('quiz history retries without saving or deleting sessions', (
    tester,
  ) async {
    final repository = _QuizHistoryRepository();
    final first = StreamController<List<QuizSession>>.broadcast();
    final second = StreamController<List<QuizSession>>.broadcast();
    addTearDown(first.close);
    addTearDown(second.close);
    var subscriptions = 0;
    when(repository.watchHistory).thenAnswer(
      (_) => ++subscriptions == 1 ? first.stream : second.stream,
    );
    final cubit = QuizSessionHistoryCubit(repository: repository);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      _app(
        BlocProvider.value(
          value: cubit,
          child: QuizSessionHistoryScreen(onItemTapped: (_) {}),
        ),
      ),
    );
    first.addError(StateError('local database unavailable'));
    await tester.pumpAndSettle();
    expect(cubit.state, isA<QuizSessionHistoryError>());
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.runAsync(() async {
      final loading = cubit.stream.firstWhere(
        (state) => state is QuizSessionHistoryLoading,
      );
      await tester.tap(find.text('Spróbuj ponownie'));
      await loading;
    });
    await tester.pump();
    expect(first.hasListener, isFalse);
    expect(subscriptions, 2);
    second.add([]);
    await tester.pump();
    expect(cubit.state, isA<QuizSessionHistoryEmpty>());
    verifyNever(repository.clearAll);
    // Only watchHistory is called; retry cannot repeat a quiz or change data.
    verify(repository.watchHistory).called(2);
    verifyNoMoreInteractions(repository);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final language in ['pl', 'en', 'de', 'es', 'fr']) {
    testWidgets(
      'both history errors fit short windows and large text: $language',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 240);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final breedsRepository = _BreedsHistoryRepository();
        final quizRepository = _QuizHistoryRepository();
        when(breedsRepository.watchHistory).thenAnswer(
          (_) => Stream.error(StateError('database')),
        );
        when(quizRepository.watchHistory).thenAnswer(
          (_) => Stream.error(StateError('database')),
        );
        final breeds = BreedsHistoryCubit(repository: breedsRepository);
        final quizzes = QuizSessionHistoryCubit(repository: quizRepository);
        addTearDown(breeds.close);
        addTearDown(quizzes.close);

        for (final screen in [
          BlocProvider.value(
            value: breeds,
            child: SavedBreedsList(onItemTapped: (_) {}),
          ),
          BlocProvider.value(
            value: quizzes,
            child: QuizSessionHistoryScreen(onItemTapped: (_) {}),
          ),
        ]) {
          await tester.pumpWidget(
            _app(screen, language: language, textScale: 2),
          );
          await tester.pumpAndSettle();
          expect(find.byType(ElevatedButton), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}

Widget _app(Widget child, {String language = 'pl', double textScale = 1}) =>
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(body: child),
    );
