import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';

class SaveDogProfile {
  const SaveDogProfile({
    required this.repository,
  });

  final DogProfileRepository repository;

  Future<Result<DogProfile, AppFailure>> call(
    DogProfile profile, {
    required String requestId,
  }) => repository.saveDogProfile(profile, requestId: requestId);
}
