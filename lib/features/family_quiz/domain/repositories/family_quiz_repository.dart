import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant_progress.dart';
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
    required int currentQuestionIndex,
    required int questionCount,
  });

  Future<void> markParticipantStarted({
    required String sessionId,
    required String participantId,
  });

  Future<FamilyQuizParticipantProgress> getParticipantProgress({
    required String sessionId,
    required String participantId,
  });

  Future<FamilyQuizResult> getResults({
    required String sessionId,
  });

  Future<void> closeJoining({required String sessionId});

  Future<void> reopenJoining({required String sessionId});

  Future<void> removeParticipant({
    required String sessionId,
    required String participantId,
  });

  Future<void> generateWithCompletedAnswers({required String sessionId});
}
