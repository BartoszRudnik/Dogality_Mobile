import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/widgets/explore_screen_list.dart';
import 'package:dogality/features/home/presentation/page/home_page.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loaded_view.dart';
import 'package:dogality/features/onboarding/presentation/page/onboarding_page.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source_impl.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/duo/fixtures.dart';

void main() {
  setUp(() => sl.registerSingleton<AnalyticsService>(CaptureAnalytics()));
  tearDown(sl.reset);
  for (final language in ['pl', 'en', 'de', 'es', 'fr']) {
    testWidgets('real home, onboarding and catalogue: $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final breeds = (await tester.runAsync(
        () => BreedsLocalDataSourceImpl(
          contentLanguageCode: () => language,
        ).loadBreeds(),
      ))!;
      final explore = CaptureExplore(breeds);
      sl.registerSingleton<BreedsRepository>(CaptureBreeds(breeds));
      final seen = ValueNotifier(false);
      final profiles = CaptureDogs([]);
      addTearDown(profiles.close);
      addTearDown(explore.close);
      addTearDown(seen.dispose);
      final screens = <Widget>[
        const HomePage(),
        Scaffold(
          body: MyDogsLoadedView(
            isSaving: false,
            dogs: List.generate(
              3,
              (index) => DogProfile(
                id: 'demo-$index',
                userId: 'local',
                breedId: breeds.first.id,
                breedName: breeds.first.name,
                name: 'Milo $index',
                createdAt: DateTime(2026),
                breedImageEndpointUrl: breeds.first.imageUrlEndpoint,
                trainingFocus: 'calm',
              ),
            ),
          ),
        ),
        OnboardingPage(seenOnboarding: seen, onExploreBreeds: () {}),
        RepositoryProvider<ExploreCubit>.value(
          value: explore,
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: ExploreScreenList(
                    state: ExploreLoaded(
                      allBreeds: breeds,
                      filteredBreeds: breeds.take(4).toList(),
                      unlockedReportBreedIds: breeds
                          .map((breed) => breed.id)
                          .toSet(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ];
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 2.0]) {
          for (final size in [
            const Size(320, 568),
            const Size(600, 320),
            const Size(840, 390),
          ]) {
            tester.view.physicalSize = size;
            for (final screen in screens) {
              await tester.pumpWidget(
                MaterialApp(
                  locale: Locale(language),
                  theme: ThemeData(brightness: brightness),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(scale),
                      disableAnimations: true,
                    ),
                    child: child!,
                  ),
                  home: BlocProvider<DogProfileCubit>.value(
                    value: profiles,
                    child: screen,
                  ),
                ),
              );
              await tester.pump(const Duration(milliseconds: 300));
              expect(
                tester.takeException(),
                isNull,
                reason:
                    '$language $brightness $scale $size ${screen.runtimeType}',
              );
            }
          }
        }
      }
    });
  }
  testWidgets('reading viewport is capped at 720 and leaves safe margins', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DogalityContent(child: SizedBox(key: ValueKey('reading'))),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const ValueKey('reading'))).width, 720);
  });
}
