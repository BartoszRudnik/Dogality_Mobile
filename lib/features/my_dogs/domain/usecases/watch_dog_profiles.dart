import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';

class WatchDogProfiles {
  const WatchDogProfiles({
    required this.repository,
  });

  final DogProfileRepository repository;

  Stream<List<DogProfile>> call(String userId) =>
      repository.watchDogProfiles(userId);
}
