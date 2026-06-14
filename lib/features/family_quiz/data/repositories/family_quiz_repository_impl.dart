import 'package:dogality/features/family_quiz/data/datasources/family_quiz_datasource.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session_lookup.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class FamilyQuizRepositoryImpl implements FamilyQuizRepository {
  FamilyQuizRepositoryImpl({
    required FamilyQuizRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final FamilyQuizRemoteDataSource _remoteDataSource;

  @override
  Future<FamilyQuizSession> createSession({
    required String hostDeviceId,
    required String hostDisplayName,
    required String questionSetVersion,
  }) {
    return _remoteDataSource.createSession(
      hostDeviceId: hostDeviceId,
      hostDisplayName: hostDisplayName,
      questionSetVersion: questionSetVersion,
    );
  }

  @override
  Future<FamilyQuizSession> joinSession({
    required String sessionCode,
    required String deviceId,
    required String displayName,
  }) {
    return _remoteDataSource.joinSession(
      sessionCode: sessionCode,
      deviceId: deviceId,
      displayName: displayName,
    );
  }

  @override
  Stream<FamilyQuizSession> watchSession({
    required String sessionId,
    required String deviceId,
  }) {
    return _remoteDataSource.watchSession(
      sessionId: sessionId,
    );
  }

  @override
  Stream<List<FamilyQuizSessionLookup>> watchActiveSessions({
    required String userId,
  }) {
    return _remoteDataSource.watchActiveSessions(userId: userId);
  }

  @override
  Future<void> submitAnswers({
    required String sessionId,
    required String participantId,
    required String deviceId,
    required Map<String, dynamic> answers,
  }) {
    return _remoteDataSource.submitAnswers(
      sessionId: sessionId,
      participantId: participantId,
      deviceId: deviceId,
      answers: answers,
    );
  }

  @override
  Future<void> markParticipantStarted({
    required String sessionId,
    required String participantId,
  }) {
    return _remoteDataSource.markParticipantStarted(
      sessionId: sessionId,
      participantId: participantId,
    );
  }

  @override
  Future<void> markParticipantCompleted({
    required String sessionId,
    required String participantId,
  }) {
    return _remoteDataSource.markParticipantCompleted(
      sessionId: sessionId,
      participantId: participantId,
    );
  }

  @override
  Future<FamilyQuizResult> getResults({
    required String sessionId,
  }) {
    return _remoteDataSource.getResults(
      sessionId: sessionId,
    );
  }

  @override
  Stream<List<FamilyQuizSessionLookup>> watchPastSessions({
    required String userId,
  }) {
    return _remoteDataSource.watchPastSessions(userId: userId);
  }
}
