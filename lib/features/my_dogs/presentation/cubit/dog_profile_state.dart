part of 'dog_profile_cubit.dart';

sealed class DogProfileState extends Equatable {
  const DogProfileState();

  @override
  List<Object?> get props => [];
}

class DogProfileInitial extends DogProfileState {}

class DogProfileLoading extends DogProfileState {}

class DogProfileLoaded extends DogProfileState {
  const DogProfileLoaded({
    required this.dogs,
  });

  final List<DogProfile> dogs;

  @override
  List<Object?> get props => [dogs];
}

class DogProfileDeleting extends DogProfileState {
  const DogProfileDeleting({
    required this.dogs,
    required this.deletingDogId,
  });

  final List<DogProfile> dogs;
  final String deletingDogId;

  @override
  @override
  List<Object?> get props => [dogs, deletingDogId];
}

class DogProfileSaving extends DogProfileState {
  const DogProfileSaving({
    required this.dogs,
  });

  final List<DogProfile> dogs;

  @override
  List<Object?> get props => [dogs];
}

class DogProfileError extends DogProfileState {
  const DogProfileError({
    required this.message,
    this.requiresPremium = false,
  });

  final String message;
  final bool requiresPremium;

  @override
  List<Object?> get props => [message, requiresPremium];
}
