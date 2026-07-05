part of 'shelter_session_cubit.dart';

enum ShelterSessionStatus {
  initial,
  loading,
  ready,
  noAccess,
  failure,
}

class ShelterSessionState extends Equatable {
  const ShelterSessionState({
    this.status = ShelterSessionStatus.initial,
    this.shelter,
    this.errorMessage,
  });

  final ShelterSessionStatus status;
  final ShelterProfile? shelter;
  final String? errorMessage;

  ShelterSessionState copyWith({
    ShelterSessionStatus? status,
    ShelterProfile? shelter,
    String? errorMessage,
  }) {
    return ShelterSessionState(
      status: status ?? this.status,
      shelter: shelter ?? this.shelter,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, shelter, errorMessage];
}
