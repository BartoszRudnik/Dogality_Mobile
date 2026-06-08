import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class CreateFamilyQuizSession {
  CreateFamilyQuizSession({
    required this.repository,
  });

  final FamilyQuizRepository repository;

  Future<FamilyQuizSession> call({
    required String hostDeviceId,
    required String hostDisplayName,
    required String questionSetVersion,
  }) {
    return repository.createSession(
      hostDeviceId: hostDeviceId,
      hostDisplayName: hostDisplayName,
      questionSetVersion: questionSetVersion,
    );
  }
}
