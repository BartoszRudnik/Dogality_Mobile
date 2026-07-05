import 'package:get_it/get_it.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/shelters/presentation/cubit/shelter_session_cubit.dart';
import '../../features/offers/presentation/cubit/offers_cubit.dart';

final sl = GetIt.instance;

Future<void> initInjectionContainer() async {
  sl
    ..registerFactory<AuthCubit>(AuthCubit.new)
    ..registerFactory<ShelterSessionCubit>(ShelterSessionCubit.new)
    ..registerFactory<OffersCubit>(OffersCubit.new);
}
