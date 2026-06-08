import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class MarkFamilyQuizParticipantStarted {
  MarkFamilyQuizParticipantStarted({
    required this.repository,
  });

  final FamilyQuizRepository repository;

  Future<void> call({
    required String sessionId,
    required String participantId,
  }) {
    return repository.markParticipantStarted(
      sessionId: sessionId,
      participantId: participantId,
    );
  }
}
