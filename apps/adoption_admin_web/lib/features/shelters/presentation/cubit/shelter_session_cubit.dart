import 'package:adoption_admin_web/features/shelters/domain/shelter_profile.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'shelter_session_state.dart';

class ShelterSessionCubit extends Cubit<ShelterSessionState> {
  ShelterSessionCubit() : super(const ShelterSessionState());

  Future<void> resolveForUser(String userId) async {
    emit(state.copyWith(status: ShelterSessionStatus.loading));

    await Future<void>.delayed(const Duration(milliseconds: 400));

    emit(
      state.copyWith(
        status: ShelterSessionStatus.ready,
        shelter: ShelterProfile(
          id: 'demo-shelter',
          name: 'Demo Shelter',
          city: 'Warsaw',
          region: 'Mazowieckie',
          country: 'Poland',
          verified: true,
          ownerId: userId,
          adminIds: [userId],
        ),
      ),
    );
  }

  void clear() {
    emit(const ShelterSessionState(status: ShelterSessionStatus.initial));
  }
}
