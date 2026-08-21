import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class ManageFamilyQuizSession {
  ManageFamilyQuizSession({required this.repository});

  final FamilyQuizRepository repository;

  Future<void> closeJoining({required String sessionId}) =>
      repository.closeJoining(sessionId: sessionId);

  Future<void> reopenJoining({required String sessionId}) =>
      repository.reopenJoining(sessionId: sessionId);

  Future<void> removeParticipant({
    required String sessionId,
    required String participantId,
  }) => repository.removeParticipant(
    sessionId: sessionId,
    participantId: participantId,
  );

  Future<void> generateWithCompletedAnswers({required String sessionId}) =>
      repository.generateWithCompletedAnswers(sessionId: sessionId);
}
