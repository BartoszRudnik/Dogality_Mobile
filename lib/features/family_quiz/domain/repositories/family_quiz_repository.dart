import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session_lookup.dart';

abstract class FamilyQuizRepository {
  Future<FamilyQuizSession> createSession({
    required String hostDeviceId,
    required String hostDisplayName,
    required String questionSetVersion,
  });

  Future<FamilyQuizSession> joinSession({
    required String sessionCode,
    required String deviceId,
    required String displayName,
  });

  Stream<FamilyQuizSession> watchSession({
    required String sessionId,
    required String deviceId,
  });

  Stream<List<FamilyQuizSessionLookup>> watchActiveSessions({
    required String userId,
  });

  Stream<List<FamilyQuizSessionLookup>> watchPastSessions({
    required String userId,
  });

  Future<void> submitAnswers({
    required String sessionId,
    required String participantId,
    required String deviceId,
    required Map<String, dynamic> answers,
  });

  Future<void> markParticipantStarted({
    required String sessionId,
    required String participantId,
  });

  Future<void> markParticipantCompleted({
    required String sessionId,
    required String participantId,
  });

  Future<FamilyQuizResult> getResults({
    required String sessionId,
  });
}
