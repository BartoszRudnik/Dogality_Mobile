part of 'deep_link_cubit.dart';

abstract class DeepLinkState {}

class DeepLinkInitial extends DeepLinkState {}

class DeepLinkBreedDetected extends DeepLinkState {
  DeepLinkBreedDetected(this.breed);
  final Breed breed;
}

class DeepLinkError extends DeepLinkState {
  DeepLinkError(this.message);
  final String message;
}
