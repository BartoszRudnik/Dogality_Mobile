import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class WatchFamilyQuizSession {
  WatchFamilyQuizSession({
    required this.repository,
  });

  final FamilyQuizRepository repository;

  Stream<FamilyQuizSession> call({
    required String sessionId,
    required String deviceId,
  }) {
    return repository.watchSession(
      sessionId: sessionId,
      deviceId: deviceId,
    );
  }
}
