import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';

class DeleteDogProfile {
  const DeleteDogProfile({
    required this.repository,
  });

  final DogProfileRepository repository;

  Future<Result<void, AppFailure>> call(String userId, String dogId) =>
      repository.deleteDogProfile(userId, dogId);
}
