import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';

class WatchDog {
  const WatchDog({
    required this.repository,
  });

  final DogProfileRepository repository;

  Stream<DogProfile> call(String dogId, String userId) => repository.watchDog(dogId, userId);
}
