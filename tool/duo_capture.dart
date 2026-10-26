// A separate debug entrypoint for real UI captures with local demo data.
// It initializes no Firebase, RevenueCat, wallet, or production repositories.
import 'dart:convert';
import 'dart:io';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/breed_details/presentation/screen/breed_details_screen.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/screen/breed_comparison_screen.dart';
import 'package:dogality/features/explore/presentation/screen/explore_screen.dart';
import 'package:dogality/features/home/presentation/page/home_page.dart';
import 'package:dogality/features/home/presentation/widgets/adaptive_navigation_scaffold.dart';
import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/screen/my_dogs_screen.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source_impl.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:dogality/features/theme/presentation/constants/app_theme.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'duo/fixtures.dart';

final capture = ValueNotifier<(String, String, List<Breed>)>((
  'home',
  'en',
  [],
));
final captureErrors = <String>[];

Future<void> main() async {
  if (!kDebugMode) throw StateError('Capture entrypoint is debug-only');
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([]);
  HydratedBloc.storage = CaptureStorage();
  sl
    ..registerSingleton<AnalyticsService>(CaptureAnalytics())
    ..registerSingleton<ReviewService>(CaptureReview())
    ..registerFactory<BreedReportCubit>(CaptureReport.new);
  FlutterError.onError = (details) {
    captureErrors.add(details.exceptionAsString());
    FlutterError.presentError(details);
  };
  await selectScene('home', 'en');
  runApp(const CaptureApp());
  // Local debug process only; never compiled into the shipping entrypoint.
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8127);
  await for (final request in server) {
    try {
      if (request.uri.path == '/scene') {
        await selectScene(
          request.uri.queryParameters['screen'] ?? 'home',
          request.uri.queryParameters['locale'] ?? 'en',
        );
        await WidgetsBinding.instance.endOfFrame;
      }
      final size = WidgetsBinding.instance.platformDispatcher.views.first;
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'screen': capture.value.$1,
          'locale': capture.value.$2,
          'physicalWidth': size.physicalSize.width,
          'physicalHeight': size.physicalSize.height,
          'scale': size.devicePixelRatio,
          'errors': captureErrors,
        }),
      );
    } on Object catch (error) {
      request.response.statusCode = 500;
      request.response.write(error.toString());
    }
    await request.response.close();
  }
}

Future<void> selectScene(String screen, String locale) async {
  if (![
        'home',
        'quiz',
        'explore',
        'details',
        'comparison',
        'dogs',
      ].contains(screen) ||
      AppLocale.fromLanguageCode(locale) == null) {
    throw ArgumentError('Unknown capture scene or locale');
  }
  final breeds = await BreedsLocalDataSourceImpl(
    contentLanguageCode: () => locale,
  ).loadBreeds();
  if (sl.isRegistered<BreedsRepository>()) {
    await sl.unregister<BreedsRepository>();
  }
  sl.registerSingleton<BreedsRepository>(CaptureBreeds(breeds));
  capture.value = (screen, locale, List<Breed>.of(breeds));
}

class CaptureApp extends StatelessWidget {
  const CaptureApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: capture,
    builder: (context, value, _) {
      final (screen, locale, breeds) = value;
      final first = breeds.firstWhere(
        (breed) => breed.id == 'golden_retriever',
        orElse: () => breeds.first,
      );
      final second = breeds.firstWhere(
        (breed) => breed.id == 'labrador_retriever',
        orElse: () => breeds[1],
      );
      final dogs = [
        DogProfile(
          id: 'demo-milo',
          userId: 'local-demo',
          breedId: first.id,
          breedName: first.name,
          name: 'Milo',
          createdAt: DateTime(2026),
          breedImageEndpointUrl: first.imageUrlEndpoint,
          trainingFocus: 'calm',
        ),
      ];
      return MultiBlocProvider(
        key: ValueKey('$screen-$locale'),
        providers: [
          BlocProvider<LocaleCubit>(
            create: (_) =>
                LocaleCubit()
                  ..selectLocale(AppLocale.fromLanguageCode(locale)!),
          ),
          BlocProvider<QuizCubit>(
            create: (_) => QuizCubit(
              totalQuestions: 13,
              analyticsService: sl<AnalyticsService>(),
            ),
          ),
          BlocProvider<ExploreCubit>(create: (_) => CaptureExplore(breeds)),
          BlocProvider<BreedDetailsCubit>(create: (_) => CaptureDetails()),
          BlocProvider<ComparisonCubit>(create: (_) => CaptureComparison()),
          BlocProvider<DogProfileCubit>(create: (_) => CaptureDogs(dogs)),
          BlocProvider<PremiumCubit>(create: (_) => CapturePremium()),
          BlocProvider<AuthCubit>(create: (_) => CaptureAuth()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          home: switch (screen) {
            'quiz' => const QuizScreen(),
            'details' => BreedDetailsScreen(breed: first, matchPercentage: 0),
            'comparison' => BreedComparisonScreen(
              breedA: first,
              breedB: second,
              analyticsSource: 'capture',
            ),
            _ => AdaptiveNavigationScaffold(
              selectedIndex: screen == 'explore'
                  ? 1
                  : screen == 'dogs'
                  ? 3
                  : 0,
              onDestinationSelected: (_) {},
              body: switch (screen) {
                'explore' => const ExploreScreen(),
                'dogs' => const MyDogsScreen(),
                _ => const HomePage(),
              },
            ),
          },
        ),
      );
    },
  );
}
