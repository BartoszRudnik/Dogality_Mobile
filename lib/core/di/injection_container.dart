import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/history/data/local/db/app_database.dart';
import 'package:dogality/features/history/data/repositories/history_repository_impl.dart';
import 'package:dogality/features/history/domain/repositories/history_repository.dart';
import 'package:dogality/features/history/presentation/cubit/history_cubit.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source_impl.dart';
import 'package:dogality/features/quiz/data/repositories/breeds_repository_impl.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/results/domain/services/matching_engine.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> initInjectionContainer() async {
  final appDatabase = AppDatabase();
  sl.registerLazySingleton<AppDatabase>(() => appDatabase);

  sl.registerLazySingleton<MatchingEngine>(() => MatchingEngine());

  sl.registerLazySingleton<ReviewService>(() => ReviewService());

  sl.registerLazySingleton<AnalyticsService>(() => AnalyticsService());

  sl.registerLazySingleton<BreedsLocalDataSource>(
    () => BreedsLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<BreedsRepository>(
    () => BreedsRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<HistoryRepository>(
    () => HistoryRepositoryImpl(db: sl(), breedsRepository: sl()),
  );

  sl.registerLazySingleton<CalculateMatchUseCase>(
    () =>
        CalculateMatchUseCase(breedsRepository: sl(), matchingEngine: sl()),
  );

  sl.registerLazySingleton<ThemeCubit>(() => ThemeCubit());

  sl.registerFactory<QuizCubit>(
    () => QuizCubit(
      totalQuestions: quizQuestions.length,
      analyticsService: sl(),
    ),
  );

  sl.registerFactory<ResultsCubit>(
    () => ResultsCubit(calculateMatchUseCase: sl(), analyticsService: sl()),
  );

  sl.registerFactory<ExploreCubit>(
    () => ExploreCubit(repository: sl(), analyticsService: sl()),
  );

  sl.registerFactory<HistoryCubit>(() => HistoryCubit(repository: sl()));

  sl.registerFactoryParam<BreedDetailsCubit, Breed, int>(
    (breed, matchPercentage) => BreedDetailsCubit(
      analyticsService: sl(),
      reviewService: sl(),
      historyRepository: sl(),
      breed: breed,
      matchPercentage: matchPercentage,
    ),
  );
}
