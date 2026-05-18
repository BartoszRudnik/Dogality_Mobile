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
  });

  final String message;

  @override
  List<Object?> get props => [message];
}
