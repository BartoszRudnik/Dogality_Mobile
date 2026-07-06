import 'package:adoption_admin_web/features/offers/presentation/cubit/edit_offer_cubit.dart';
import 'package:adoption_admin_web/features/offers/presentation/cubit/offer_detail_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/offers/data/offers_remote_data_source.dart';
import '../../features/offers/data/offers_repository.dart';
import '../../features/offers/data/photo_upload_remote_data_source.dart';
import '../../features/offers/data/photo_upload_repository.dart';
import '../../features/offers/presentation/cubit/create_offer_cubit.dart';
import '../../features/offers/presentation/cubit/offers_cubit.dart';
import '../../features/offers/presentation/cubit/photo_upload_cubit.dart';
import '../../features/shelters/presentation/cubit/shelter_session_cubit.dart';

final sl = GetIt.instance;

Future<void> initInjectionContainer() async {
  sl
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance)
    ..registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance)
    ..registerLazySingleton<OffersRemoteDataSource>(
      () => OffersRemoteDataSource(sl()),
    )
    ..registerLazySingleton<OffersRepository>(
      () => OffersRepository(sl()),
    )
    ..registerLazySingleton<PhotoUploadRemoteDataSource>(
      () => PhotoUploadRemoteDataSource(sl(), sl()),
    )
    ..registerLazySingleton<PhotoUploadRepository>(
      () => PhotoUploadRepository(sl()),
    )
    ..registerFactory<AuthCubit>(() => AuthCubit(sl()))
    ..registerFactory<ShelterSessionCubit>(() => ShelterSessionCubit(sl()))
    ..registerFactory<OffersCubit>(() => OffersCubit(sl()))
    ..registerFactory<CreateOfferCubit>(() => CreateOfferCubit(sl()))
    ..registerFactory<PhotoUploadCubit>(() => PhotoUploadCubit(sl()))
    ..registerFactory<OfferDetailCubit>(() => OfferDetailCubit(sl(), sl()))
    ..registerFactory<EditOfferCubit>(() => EditOfferCubit(sl()));
}
