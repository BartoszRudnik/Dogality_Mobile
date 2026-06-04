import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';

class CompleteTrainingSession {
  const CompleteTrainingSession({
    required this.repository,
  });

  final DogProfileRepository repository;

  Future<void> call({
    required String dogId,
    required String sessionId,
    required String userId,
    required String planCategory,
  }) {
    return repository.completeSession(
      dogId,
      sessionId,
      userId,
      planCategory,
    );
  }
}
