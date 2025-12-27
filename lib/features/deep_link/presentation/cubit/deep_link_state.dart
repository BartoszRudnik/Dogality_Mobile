part of 'deep_link_cubit.dart';

abstract class DeepLinkState {}

class DeepLinkInitial extends DeepLinkState {}

class DeepLinkBreedDetected extends DeepLinkState {
  DeepLinkBreedDetected(this.breedId);
  final String breedId;
}
