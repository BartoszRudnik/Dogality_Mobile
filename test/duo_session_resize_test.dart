import 'dart:async';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/pdf_generator_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/breed_details/presentation/screen/breed_details_screen.dart';
import 'package:dogality/features/breed_details/presentation/widgets/header_section.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/breed_report/presentation/screen/breed_report_screen.dart';
import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:dogality/features/dog_training/presentation/cubit/training_session_cubit.dart';
import 'package:dogality/features/dog_training/presentation/screen/training_session_screen.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/screen/breed_comparison_screen.dart';
import 'package:dogality/features/explore/presentation/widgets/explore_screen_list.dart';
import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_level.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/widget/add_dog_bottom_sheet.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source_impl.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../tool/duo/fixtures.dart';

Widget app(Widget child, String locale, {double scale = 1}) => MaterialApp(
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: child,
);

void main() {
  setUp(() {
    HydratedBloc.storage = CaptureStorage();
    sl
      ..registerSingleton<AnalyticsService>(CaptureAnalytics())
      ..registerSingleton<ReviewService>(CaptureReview())
      ..registerSingleton<PDFGeneratorService>(PDFGeneratorService());
  });
  tearDown(sl.reset);
  const sizes = [
    Size(390, 700),
    Size(669, 951),
    Size(951, 669),
    Size(600, 320),
    Size(320, 568),
  ];

  for (final language in ['pl', 'en', 'de', 'es', 'fr']) {
    testWidgets('quiz keeps answers and controller when resized: $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = sizes.first;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final locale = LocaleCubit()
        ..selectLocale(AppLocale.fromLanguageCode(language)!);
      final quiz = QuizCubit(
        totalQuestions: 13,
        analyticsService: sl<AnalyticsService>(),
      );
      addTearDown(locale.close);
      addTearDown(quiz.close);
      await quiz.selectAnswer(questionId: 'living_space', answer: 1);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: locale),
            BlocProvider.value(value: quiz),
          ],
          child: app(const QuizScreen(), language, scale: 2),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final answers = {...quiz.state.userAnswers};
      for (final size in sizes) {
        tester.view.physicalSize = size;
        await tester.pump(const Duration(milliseconds: 300));
        expect(quiz.state.userAnswers, answers);
        expect(quiz.state.currentIndex, 1);
        expect(find.byType(QuestionCard), findsWidgets);
        expect(tester.takeException(), isNull, reason: '$language $size');
      }
    });
  }

  testWidgets('comparison selection, search and scroll survive resizing', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = sizes.first;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final breeds = (await tester.runAsync(
      () => BreedsLocalDataSourceImpl(
        contentLanguageCode: () => 'pl',
      ).loadBreeds(),
    ))!;
    final cubit = CaptureExplore(breeds)
      ..toggleSelectionMode()
      ..toggleBreedSelection(breeds.first.id);
    final scroll = ScrollController();
    addTearDown(cubit.close);
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      RepositoryProvider<ExploreCubit>.value(
        value: cubit,
        child: app(
          Scaffold(
            body: CustomScrollView(
              controller: scroll,
              slivers: [ExploreScreenList(state: cubit.state)],
            ),
          ),
          'pl',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    scroll.jumpTo(100);
    for (final size in sizes) {
      tester.view.physicalSize = size;
      await tester.pump(const Duration(milliseconds: 300));
      expect((cubit.state as ExploreLoaded).selectedIds, {breeds.first.id});
      expect(scroll.offset, 100);
      expect(tester.takeException(), isNull);
    }
    cubit.searchBreeds(breeds.first.name);
    tester.view.physicalSize = const Size(840, 390);
    await tester.pump();
    expect((cubit.state as ExploreLoaded).searchQuery, breeds.first.name);
  });

  testWidgets('wide breed details keep one report availability subscription', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = sizes.first;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final breeds = (await tester.runAsync(
      () => BreedsLocalDataSourceImpl(
        contentLanguageCode: () => 'en',
      ).loadBreeds(),
    ))!;
    final reports = <CaptureReport>[];
    sl.registerFactory<BreedReportCubit>(() {
      final report = CaptureReport();
      reports.add(report);
      return report;
    });
    final details = CaptureDetails();
    addTearDown(details.close);
    await tester.pumpWidget(
      BlocProvider<BreedDetailsCubit>.value(
        value: details,
        child: app(
          BreedDetailsScreen(breed: breeds.first, matchPercentage: 0),
          'en',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // The report action starts below the image, so build it before resizing.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
    await tester.pump(const Duration(milliseconds: 300));
    addTearDown(tester.view.resetPadding);
    for (final size in sizes) {
      tester.view.physicalSize = size;
      final landscape = size.width > size.height;
      tester.view.padding = landscape
          ? const FakeViewPadding(left: 44, right: 34)
          : FakeViewPadding.zero;
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.getTopLeft(find.byType(HeaderSection)).dx,
        greaterThanOrEqualTo((landscape ? 44 : 0) + 24),
      );
      expect(reports, hasLength(1));
      expect(reports.single.availabilityChecks, 1);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 16));
  });

  testWidgets('training keeps its step and does not repeat an in-flight save', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = sizes.first;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const session = TrainingSession(
      id: 'resize-session',
      day: 1,
      title: 'Calm check-in',
      tip: '',
      steps: ['Wait for a calm moment.', 'Reward a check-in.'],
    );
    final pending = Completer<SessionCompletionResult>();
    var saves = 0;
    final cubit = TrainingSessionCubit(
      session: session,
      analyticsService: sl<AnalyticsService>(),
      onComplete: (_, _, _) {
        saves++;
        return pending.future;
      },
    );
    await cubit.nextStep();
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: app(
          TrainingSessionScreen(
            title: session.title,
            session: session,
            planCategory: 'calm',
            planId: 'demo',
            isFree: true,
            dog: DogProfile(
              id: 'demo',
              userId: 'local',
              breedId: 'demo',
              breedName: 'Demo',
              name: 'Milo',
              createdAt: DateTime(2026),
              breedImageEndpointUrl: '',
            ),
          ),
          'en',
          scale: 2,
        ),
      ),
    );
    final saving = cubit.finish('calm', 'demo');
    for (final size in sizes) {
      tester.view.physicalSize = size;
      await tester.pump(const Duration(milliseconds: 300));
      expect(cubit.state.currentStepIndex, 1);
      expect(cubit.state.isCompleting, isTrue);
      expect(saves, 1);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
    pending.complete(
      const SessionCompletionResult(
        xpGained: 20,
        newStreak: 1,
        newXp: 20,
        newLevel: DogLevel.pup,
        leveledUp: false,
      ),
    );
    await saving;
  });

  testWidgets('report resize does not remount or request review again', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = sizes.first;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final breeds = (await tester.runAsync(
      () => BreedsLocalDataSourceImpl(
        contentLanguageCode: () => 'en',
      ).loadBreeds(),
    ))!;
    await tester.pumpWidget(
      app(
        BreedReportScreen(
          breed: breeds.first,
          report: const BreedReport(
            markdownContent: '# Demo\n\nA local report.',
          ),
        ),
        'en',
      ),
    );
    await tester.pump();
    final state = tester.state(find.byType(BreedReportScreen));
    for (final size in sizes) {
      tester.view.physicalSize = size;
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.state(find.byType(BreedReportScreen)), same(state));
      expect((sl<ReviewService>() as CaptureReview).requests, 1);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('open dog form retains name and keyboard handling', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = sizes.first;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final breeds = (await tester.runAsync(
      () => BreedsLocalDataSourceImpl(
        contentLanguageCode: () => 'en',
      ).loadBreeds(),
    ))!;
    sl.registerSingleton<BreedsRepository>(CaptureBreeds(breeds));
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => const AddDogBottomSheet(),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
        'en',
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Milo');
    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.viewInsets = const FakeViewPadding(bottom: 150);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Milo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('both breeds stay visible on short comparison with large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final breeds = (await tester.runAsync(
      () => BreedsLocalDataSourceImpl(
        contentLanguageCode: () => 'de',
      ).loadBreeds(),
    ))!;
    final comparison = CaptureComparison();
    addTearDown(comparison.close);
    await tester.pumpWidget(
      BlocProvider<ComparisonCubit>.value(
        value: comparison,
        child: app(
          BreedComparisonScreen(
            breedA: breeds.first,
            breedB: breeds[1],
            analyticsSource: 'test',
          ),
          'de',
          scale: 2,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    for (final size in sizes) {
      tester.view.physicalSize = size;
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(breeds.first.name), findsWidgets);
      expect(find.text(breeds[1].name), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });
}
