import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';

class CompleteTrainingSession {
  const CompleteTrainingSession({
    required this.repository,
  });

  final DogProfileRepository repository;

  Future<SessionCompletionResult> call({
    required String dogId,
    required String sessionId,
    required String userId,
    required String planCategory,
    required String planId,
  }) {
    return repository.completeSession(
      dogId,
      sessionId,
      userId,
      planCategory,
      planId,
    );
  }
}
