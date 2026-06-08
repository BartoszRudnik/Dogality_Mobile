import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class JoinFamilyQuizSession {
  JoinFamilyQuizSession({
    required this.repository,
  });

  final FamilyQuizRepository repository;

  Future<FamilyQuizSession> call({
    required String sessionCode,
    required String deviceId,
    required String displayName,
  }) {
    return repository.joinSession(
      sessionCode: sessionCode,
      deviceId: deviceId,
      displayName: displayName,
    );
  }
}
