import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant_progress.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class GetFamilyQuizParticipantProgress {
  GetFamilyQuizParticipantProgress({required this.repository});

  final FamilyQuizRepository repository;

  Future<FamilyQuizParticipantProgress> call({
    required String sessionId,
    required String participantId,
  }) {
    return repository.getParticipantProgress(
      sessionId: sessionId,
      participantId: participantId,
    );
  }
}
