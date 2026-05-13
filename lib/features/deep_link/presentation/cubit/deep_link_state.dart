part of 'deep_link_cubit.dart';

abstract class DeepLinkState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DeepLinkInitial extends DeepLinkState {}

class DeepLinkBreedDetected extends DeepLinkState {
  DeepLinkBreedDetected(this.breed);
  final Breed breed;

  @override
  List<Object?> get props => [breed];
}

class DeepLinkError extends DeepLinkState {
  DeepLinkError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
