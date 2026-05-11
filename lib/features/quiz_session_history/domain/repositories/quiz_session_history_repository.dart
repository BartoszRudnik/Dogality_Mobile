import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';

abstract interface class QuizSessionHistoryRepository {
  Stream<List<QuizSession>> watchHistory();
  Future<QuizSession?> getSessionDetails(String sessionId);
  Future<void> saveSession(QuizSession session);
  Future<void> deleteSession(String sessionId);
  Future<void> clearAll();
}
