import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class MarkFamilyQuizParticipantCompleted {
  MarkFamilyQuizParticipantCompleted({
    required this.repository,
  });

  final FamilyQuizRepository repository;

  Future<void> call({
    required String sessionId,
    required String participantId,
  }) {
    return repository.markParticipantCompleted(
      sessionId: sessionId,
      participantId: participantId,
    );
  }
}
