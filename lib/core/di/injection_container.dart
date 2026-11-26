import 'package:app_links/app_links.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/app_session_sync_service.dart';
import 'package:dogality/core/services/mail_launcher_service.dart';
import 'package:dogality/core/services/nonce_service.dart';
import 'package:dogality/core/services/pdf_generator_service.dart';
import 'package:dogality/core/services/purchase_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/core/services/share_service.dart';
import 'package:dogality/core/services/storage_service.dart';
import 'package:dogality/core/services/update_service.dart';
import 'package:dogality/features/adoption/data/datasources/adoption_remote_datasource.dart';
import 'package:dogality/features/adoption/data/datasources/shelters_remote_datasource.dart';
import 'package:dogality/features/adoption/data/repositories/adoption_repository_impl.dart';
import 'package:dogality/features/adoption/domain/repositories/adoption_repository.dart';
import 'package:dogality/features/adoption/domain/usecases/create_adoption_offer.dart';
import 'package:dogality/features/adoption/domain/usecases/get_adoption_offer.dart';
import 'package:dogality/features/adoption/domain/usecases/get_adoption_offers.dart';
import 'package:dogality/features/adoption/domain/usecases/get_recommended_offers_for_breed.dart';
import 'package:dogality/features/adoption/domain/usecases/update_adoption_offer_status.dart';
import 'package:dogality/features/adoption/domain/usecases/upload_adoption_photo.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_details_cubit.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_filter_cubit.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_list_cubit.dart';
import 'package:dogality/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:dogality/features/auth/domain/repositories/auth_repository.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/auth/presentation/cubit/login_cubit.dart';
import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/breed_report/data/datasources/breed_report_datasource.dart';
import 'package:dogality/features/breed_report/data/datasources/breed_report_remote_datasource.dart';
import 'package:dogality/features/breed_report/data/repositories/breed_report_availability_impl.dart';
import 'package:dogality/features/breed_report/data/repositories/breed_report_repository_impl.dart';
import 'package:dogality/features/breed_report/domain/repositories/breed_report_availability_repository.dart';
import 'package:dogality/features/breed_report/domain/repositories/breed_report_repository.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/deep_link/data/repository/deep_link_repository_impl.dart';
import 'package:dogality/features/deep_link/domain/repository/deep_link_repository.dart';
import 'package:dogality/features/deep_link/presentation/cubit/deep_link_cubit.dart';
import 'package:dogality/features/dog_training/data/datasources/training_local_datasource.dart';
import 'package:dogality/features/dog_training/data/repository/training_repository_impl.dart';
import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:dogality/features/dog_training/domain/repository/training_repository.dart';
import 'package:dogality/features/dog_training/domain/usecases/complete_training_session.dart';
import 'package:dogality/features/dog_training/domain/usecases/get_recommended_training_plans.dart';
import 'package:dogality/features/dog_training/domain/usecases/watch_dog.dart';
import 'package:dogality/features/dog_training/presentation/cubit/dog_training_cubit.dart';
import 'package:dogality/features/dog_training/presentation/cubit/training_session_cubit.dart';
import 'package:dogality/features/explore/data/datasources/comparison_data_source.dart';
import 'package:dogality/features/explore/data/datasources/comparison_remote_data_source.dart';
import 'package:dogality/features/explore/data/repositories/comparison_repository_impl.dart';
import 'package:dogality/features/explore/domain/repositories/comparison_repository.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/family_quiz/data/datasources/family_quiz_datasource.dart';
import 'package:dogality/features/family_quiz/data/repositories/family_quiz_repository_impl.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';
import 'package:dogality/features/family_quiz/domain/usecases/create_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/get_family_quiz_participant_progress.dart';
import 'package:dogality/features/family_quiz/domain/usecases/get_family_quiz_results.dart';
import 'package:dogality/features/family_quiz/domain/usecases/join_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/manage_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/mark_family_quiz_participant_started.dart';
import 'package:dogality/features/family_quiz/domain/usecases/submit_family_quiz_answers.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_active_family_quiz_sessions.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_past_family_quiz_sessions.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/history/data/local/db/app_database.dart';
import 'package:dogality/features/history/data/repositories/breeds_history_repository_impl.dart';
import 'package:dogality/features/history/data/repositories/reports_history_repository_impl.dart';
import 'package:dogality/features/history/domain/repositories/breeds_history_repository.dart';
import 'package:dogality/features/history/domain/repositories/reports_history_repository.dart';
import 'package:dogality/features/history/presentation/cubit/breeds_history_cubit.dart';
import 'package:dogality/features/history/presentation/cubit/reports_history_cubit.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/my_dogs/data/datasource/dog_remote_datasource.dart';
import 'package:dogality/features/my_dogs/data/repository/dog_profile_repository_impl.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';
import 'package:dogality/features/my_dogs/domain/usecases/delete_dog_profie.dart';
import 'package:dogality/features/my_dogs/domain/usecases/save_dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/usecases/upload_dog_photo.dart';
import 'package:dogality/features/my_dogs/domain/usecases/watch_dog_profiles.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/network_access/data/repository/network_access_repository_impl.dart';
import 'package:dogality/features/network_access/domain/repository/network_access_repository.dart';
import 'package:dogality/features/network_access/presentation/cubit/network_access_cubit.dart';
import 'package:dogality/features/premium/data/datasources/premium_remote_data_source.dart';
import 'package:dogality/features/premium/data/repositories/premium_repository_impl.dart';
import 'package:dogality/features/premium/domain/repositories/premium_repository.dart';
import 'package:dogality/features/premium/domain/usecases/get_premium_status.dart';
import 'package:dogality/features/premium/domain/usecases/purchase_premium.dart';
import 'package:dogality/features/premium/domain/usecases/restore_premium.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source_impl.dart';
import 'package:dogality/features/quiz/data/repositories/breeds_repository_impl.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz_session_history/data/repositories/quiz_session_history_repository_impl.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_details_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:dogality/features/results/domain/services/matching_engine.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:dogality/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:dogality/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

final GetIt sl = GetIt.instance;

Future<void> initInjectionContainer() async {
  final appDatabase = AppDatabase();

  sl
    ..registerLazySingleton<FirebaseFunctions>(() => FirebaseFunctions.instance)
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance)
    ..registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance)
    ..registerLazySingleton<AppLinks>(AppLinks.new)
    ..registerLazySingleton<AppDatabase>(() => appDatabase)
    ..registerLazySingleton<MatchingEngine>(MatchingEngine.new)
    ..registerLazySingleton<InternetConnection>(
      InternetConnection.createInstance,
    )
    ..registerLazySingleton<ReviewService>(ReviewService.new)
    ..registerLazySingleton<AnalyticsService>(
      () => AnalyticsService(
        storageService: sl(),
        contentLanguageCode: () => sl<LocaleCubit>().contentLanguageCode,
      ),
    )
    ..registerLazySingleton<PurchaseService>(PurchaseService.new)
    ..registerLazySingleton<AppSessionSyncService>(
      () => AppSessionSyncService(
        purchaseService: sl(),
        authRepository: sl(),
      ),
    )
    ..registerLazySingleton<StorageService>(StorageService.new)
    ..registerLazySingleton<MailLauncherService>(MailLauncherService.new)
    ..registerLazySingleton<ShareService>(
      () => ShareService(analyticsService: sl<AnalyticsService>()),
    )
    ..registerLazySingleton<UpdateService>(UpdateService.new)
    ..registerLazySingleton<PDFGeneratorService>(PDFGeneratorService.new)
    ..registerLazySingleton<NonceService>(NonceService.new)
    ..registerLazySingleton<BreedsLocalDataSource>(
      () => BreedsLocalDataSourceImpl(
        contentLanguageCode: () => sl<LocaleCubit>().contentLanguageCode,
        analyticsService: sl<AnalyticsService>(),
      ),
    )
    ..registerLazySingleton<BreedReportDatasource>(
      () => BreedReportRemoteDatasource(
        functions: sl(),
        firestore: sl(),
        auth: sl(),
        contentLanguageCode: () => sl<LocaleCubit>().contentLanguageCode,
        analyticsService: sl<AnalyticsService>(),
      ),
    )
    ..registerLazySingleton<ComparisonDataSource>(
      () => ComparisonRemoteDataSource(
        functions: sl(),
        contentLanguageCode: () => sl<LocaleCubit>().contentLanguageCode,
        analyticsService: sl<AnalyticsService>(),
      ),
    )
    ..registerLazySingleton<TrainingLocalDataSource>(
      () => TrainingLocalDataSourceImpl(
        contentLanguageCode: () => sl<LocaleCubit>().contentLanguageCode,
        analyticsService: sl<AnalyticsService>(),
      ),
    )
    ..registerLazySingleton<AdoptionRemoteDataSource>(
      () => AdoptionRemoteDataSourceImpl(
        firestore: sl(),
        storage: sl(),
      ),
    )
    ..registerLazySingleton<SheltersRemoteDataSource>(
      () => SheltersRemoteDataSourceImpl(
        firestore: sl(),
      ),
    )
    ..registerLazySingleton<DogRemoteDataSource>(
      () => DogRemoteDataSourceImpl(
        firestore: sl(),
        storage: sl(),
        functions: sl(),
        auth: sl(),
        appCheck: FirebaseAppCheck.instance,
        crashlytics: FirebaseCrashlytics.instance,
      ),
    )
    ..registerLazySingleton<PremiumRemoteDataSource>(
      () => PremiumRemoteDataSourceImpl(
        purchaseService: sl<PurchaseService>(),
      ),
    )
    ..registerLazySingleton<FamilyQuizRemoteDataSource>(
      () => FamilyQuizRemoteDataSourceImpl(
        firestore: sl(),
        functions: sl(),
      ),
    )
    ..registerLazySingleton<TrainingRepository>(
      () => TrainingRepositoryImpl(
        localDataSource: sl(),
      ),
    )
    ..registerLazySingleton<AdoptionRepository>(
      () => AdoptionRepositoryImpl(
        adoptionDataSource: sl(),
        sheltersDataSource: sl(),
      ),
    )
    ..registerLazySingleton<BreedsRepository>(
      () => BreedsRepositoryImpl(dataSource: sl()),
    )
    ..registerLazySingleton<ComparisonRepository>(
      () => ComparisonRepositoryImpl(remoteDataSource: sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        nonceService: sl<NonceService>(),
        firebaseAuth: sl(),
        firestore: sl(),
        purchaseService: sl(),
        functions: sl(),
      ),
    )
    ..registerLazySingleton<BreedsHistoryRepository>(
      () => BreedsHistoryRepositoryImpl(db: sl(), breedsRepository: sl()),
    )
    ..registerLazySingleton<BreedReportRepository>(
      () => BreedReportRepositoryImpl(breedReportDatasource: sl()),
    )
    ..registerLazySingleton<BreedReportAvailabilityRepository>(
      () => BreedReportAvailabilityRepositoryImpl(
        breedReportRemoteDataSource: sl(),
      ),
    )
    ..registerLazySingleton<WalletRepository>(
      () => WalletRepositoryImpl(
        firestore: sl(),
        auth: sl(),
      ),
    )
    ..registerLazySingleton<ReportsHistoryRepository>(
      () => ReportsHistoryRepositoryImpl(
        auth: sl(),
        firestore: sl(),
      ),
    )
    ..registerLazySingleton<NetworkAccessRepository>(
      () => NetworkAccessRepositoryImpl(connectionChecker: sl()),
    )
    ..registerLazySingleton<DeepLinkRepository>(
      () => DeepLinkRepositoryImpl(appLinks: sl()),
    )
    ..registerLazySingleton<QuizSessionHistoryRepository>(
      () => QuizSessionHistoryRepositoryImpl(
        db: sl(),
        breedsLocalDataSource: sl(),
      ),
    )
    ..registerLazySingleton<DogProfileRepository>(
      () => DogProfileRepositoryImpl(
        dogRemoteDataSource: sl(),
      ),
    )
    ..registerLazySingleton<PremiumRepository>(
      () => PremiumRepositoryImpl(
        remoteDataSource: sl<PremiumRemoteDataSource>(),
      ),
    )
    ..registerLazySingleton<FamilyQuizRepository>(
      () => FamilyQuizRepositoryImpl(
        remoteDataSource: sl(),
      ),
    )
    ..registerLazySingleton<CalculateMatchUseCase>(
      () => CalculateMatchUseCase(
        breedsRepository: sl(),
        matchingEngine: sl(),
      ),
    )
    ..registerLazySingleton<GetRecommendedTrainingPlans>(
      () => GetRecommendedTrainingPlans(
        repository: sl(),
      ),
    )
    ..registerLazySingleton(() => WatchDogProfiles(repository: sl()))
    ..registerLazySingleton(() => SaveDogProfile(repository: sl()))
    ..registerLazySingleton(() => DeleteDogProfile(repository: sl()))
    ..registerLazySingleton(() => UploadDogPhoto(repository: sl()))
    ..registerLazySingleton(() => CompleteTrainingSession(repository: sl()))
    ..registerLazySingleton(() => WatchDog(repository: sl()))
    ..registerLazySingleton(
      () => GetPremiumStatus(repository: sl<PremiumRepository>()),
    )
    ..registerLazySingleton(
      () => PurchasePremium(repository: sl<PremiumRepository>()),
    )
    ..registerLazySingleton(
      () => RestorePremium(repository: sl<PremiumRepository>()),
    )
    ..registerLazySingleton(
      () => CreateFamilyQuizSession(repository: sl()),
    )
    ..registerLazySingleton(
      () => JoinFamilyQuizSession(repository: sl()),
    )
    ..registerLazySingleton(
      () => WatchFamilyQuizSession(repository: sl()),
    )
    ..registerLazySingleton(
      () => WatchActiveFamilyQuizSessions(repository: sl()),
    )
    ..registerLazySingleton(
      () => WatchPastFamilyQuizSessions(repository: sl()),
    )
    ..registerLazySingleton(
      () => SubmitFamilyQuizAnswers(repository: sl()),
    )
    ..registerLazySingleton(
      () => GetFamilyQuizParticipantProgress(repository: sl()),
    )
    ..registerLazySingleton(
      () => ManageFamilyQuizSession(repository: sl()),
    )
    ..registerLazySingleton(
      () => MarkFamilyQuizParticipantStarted(repository: sl()),
    )
    ..registerLazySingleton(
      () => GetFamilyQuizResults(repository: sl()),
    )
    ..registerLazySingleton(() => GetAdoptionOffers(sl()))
    ..registerLazySingleton(() => GetAdoptionOffer(sl()))
    ..registerLazySingleton(() => GetRecommendedOffersForBreed(sl()))
    ..registerLazySingleton(() => CreateAdoptionOffer(sl()))
    ..registerLazySingleton(() => UpdateAdoptionOfferStatus(sl()))
    ..registerLazySingleton(() => UploadAdoptionPhoto(sl()))
    ..registerFactory<AdoptionFilterCubit>(AdoptionFilterCubit.new)
    ..registerFactory<AdoptionListCubit>(
      () => AdoptionListCubit(
        getAdoptionOffers: sl(),
        analyticsService: sl(),
      ),
    )
    ..registerFactory<AdoptionDetailsCubit>(
      () => AdoptionDetailsCubit(
        getAdoptionOffer: sl(),
        analyticsService: sl(),
      ),
    )
    ..registerLazySingleton<ThemeCubit>(ThemeCubit.new)
    ..registerLazySingleton<LocaleCubit>(LocaleCubit.new)
    ..registerFactory<QuizCubit>(
      () => QuizCubit(
        totalQuestions: quizQuestions.length,
        analyticsService: sl(),
      ),
    )
    ..registerFactory<ResultsCubit>(
      () => ResultsCubit(
        calculateMatchUseCase: sl(),
        analyticsService: sl(),
        quizSessionHistoryRepository: sl(),
        reviewService: sl(),
      ),
    )
    ..registerFactory<ExploreCubit>(
      () => ExploreCubit(
        repository: sl(),
        analyticsService: sl(),
        historyRepository: sl(),
        reportsHistoryRepository: sl(),
        quizSessionHistoryRepository: sl(),
        storageService: sl(),
      ),
    )
    ..registerFactory<BreedsHistoryCubit>(
      () => BreedsHistoryCubit(repository: sl()),
    )
    ..registerFactory<BreedReportCubit>(
      () => BreedReportCubit(
        breedReportRepository: sl(),
        analyticsService: sl(),
        breedReportAvailabilityRepository: sl(),
        reviewService: sl(),
      ),
    )
    ..registerFactory<LoginCubit>(
      () => LoginCubit(authRepository: sl()),
    )
    ..registerFactory<AuthCubit>(
      () => AuthCubit(authRepository: sl()),
    )
    ..registerFactory<ComparisonCubit>(
      () => ComparisonCubit(
        repository: sl(),
        analyticsService: sl(),
        reviewService: sl(),
      ),
    )
    ..registerFactory<ReportsHistoryCubit>(
      () => ReportsHistoryCubit(repository: sl()),
    )
    ..registerFactory<NetworkAccessCubit>(
      () => NetworkAccessCubit(networkAccessRepository: sl()),
    )
    ..registerFactory<DeepLinkCubit>(
      () => DeepLinkCubit(deepLinkRepository: sl(), breedRepository: sl()),
    )
    ..registerFactory<QuizSessionHistoryCubit>(
      () => QuizSessionHistoryCubit(repository: sl()),
    )
    ..registerFactory<QuizSessionDetailsCubit>(
      () => QuizSessionDetailsCubit(repository: sl()),
    )
    ..registerFactoryParam<BreedDetailsCubit, Breed, int>(
      (breed, matchPercentage) => BreedDetailsCubit(
        analyticsService: sl(),
        reviewService: sl(),
        historyRepository: sl(),
        breed: breed,
        matchPercentage: matchPercentage,
      ),
    )
    ..registerFactory<DogProfileCubit>(
      () => DogProfileCubit(
        breedsRepository: sl(),
        watchDogProfiles: sl(),
        saveDogProfile: sl(),
        deleteDogProfile: sl(),
        uploadDogPhoto: sl(),
        analyticsService: sl(),
      ),
    )
    ..registerFactory<DogTrainingCubit>(
      () => DogTrainingCubit(
        getRecommendedTrainingPlans: sl(),
        watchDog: sl(),
      ),
    )
    ..registerFactoryParam<TrainingSessionCubit, TrainingSession, DogProfile>(
      (session, dogProfile) => TrainingSessionCubit(
        analyticsService: sl(),
        session: session,
        onComplete: (sessionId, planCategory, planId) async {
          final result = await sl<CompleteTrainingSession>().call(
            dogId: dogProfile.id,
            sessionId: sessionId,
            userId: dogProfile.userId,
            planCategory: planCategory,
            planId: planId,
          );

          return result;
        },
      ),
    )
    ..registerFactory<PremiumCubit>(
      () => PremiumCubit(
        getPremiumStatus: sl<GetPremiumStatus>(),
        purchasePremium: sl<PurchasePremium>(),
        restorePremium: sl<RestorePremium>(),
      ),
    )
    ..registerFactory(
      () => FamilyQuizSessionCubit(
        createSession: sl(),
        joinSession: sl(),
        watchSession: sl(),
        submitAnswers: sl(),
        getParticipantProgress: sl(),
        markStarted: sl(),
        manageSession: sl(),
        analyticsService: sl(),
      ),
    );
}
