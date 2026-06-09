import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_participant_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_result_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_session_model.dart';

abstract class FamilyQuizRemoteDataSource {
  Future<FamilyQuizSessionModel> createSession({
    required String hostDeviceId,
    required String hostDisplayName,
    required String questionSetVersion,
  });

  Future<FamilyQuizSessionModel> joinSession({
    required String sessionCode,
    required String deviceId,
    required String displayName,
  });

  Stream<FamilyQuizSessionModel> watchSession({
    required String sessionId,
  });

  Future<void> submitAnswers({
    required String sessionId,
    required String participantId,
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

  Future<FamilyQuizResultModel> getResults({
    required String sessionId,
  });
}

class FamilyQuizRemoteDataSourceImpl implements FamilyQuizRemoteDataSource {
  FamilyQuizRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseFunctions functions,
  }) : _firestore = firestore,
       _functions = functions;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  CollectionReference<Map<String, dynamic>> get _sessions => _firestore.collection('family_quiz_sessions');

  CollectionReference<Map<String, dynamic>> _participants(String sessionId) =>
      _sessions.doc(sessionId).collection('participants');

  @override
  Future<FamilyQuizSessionModel> createSession({
    required String hostDeviceId,
    required String hostDisplayName,
    required String questionSetVersion,
  }) async {
    final response = await _functions.httpsCallable('createFamilyQuizSession').call<Map<String, dynamic>>({
      'hostDeviceId': hostDeviceId,
      'hostDisplayName': hostDisplayName,
      'questionSetVersion': questionSetVersion,
    });

    final sessionId = response.data['sessionId'] as String;
    return _fetchSession(sessionId);
  }

  @override
  Future<FamilyQuizSessionModel> joinSession({
    required String sessionCode,
    required String deviceId,
    required String displayName,
  }) async {
    final response = await _functions.httpsCallable('joinFamilyQuizSession').call<Map<String, dynamic>>({
      'sessionCode': sessionCode,
      'deviceId': deviceId,
      'displayName': displayName,
    });

    final sessionId = response.data['sessionId'] as String;
    return _fetchSession(sessionId);
  }

  @override
  Stream<FamilyQuizSessionModel> watchSession({
    required String sessionId,
  }) {
    return _sessions.doc(sessionId).snapshots().asyncMap((sessionDoc) async {
      final participantSnapshot = await _participants(sessionId).get();

      final participants =
          participantSnapshot.docs
              .map(
                (doc) => FamilyQuizParticipantModel.fromFirestore(
                  doc,
                  sessionId: sessionId,
                ),
              )
              .toList()
            ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));

      return FamilyQuizSessionModel.fromFirestore(
        sessionDoc,
        participants: participants,
      );
    });
  }

  @override
  Future<void> submitAnswers({
    required String sessionId,
    required String participantId,
    required Map<String, dynamic> answers,
  }) async {
    await _participants(sessionId).doc(participantId).update({
      'answers': answers,
    });
  }

  @override
  Future<void> markParticipantStarted({
    required String sessionId,
    required String participantId,
  }) async {
    await _participants(sessionId).doc(participantId).update({
      'status': 'started',
      'started_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markParticipantCompleted({
    required String sessionId,
    required String participantId,
  }) async {
    await _functions.httpsCallable('completeFamilyQuizParticipant').call<Map<String, dynamic>>({
      'sessionId': sessionId,
      'participantId': participantId,
    });
  }

  @override
  Future<FamilyQuizResultModel> getResults({
    required String sessionId,
  }) async {
    final session = await _fetchSession(sessionId);
    final result = session.result;

    if (result == null) {
      throw StateError('Family quiz results are not ready.');
    }

    return FamilyQuizResultModel(
      sessionId: result.sessionId,
      participantCount: result.participantCount,
      matches: result.matches,
      conflicts: result.conflicts,
      generatedAt: result.generatedAt,
    );
  }

  Future<FamilyQuizSessionModel> _fetchSession(String sessionId) async {
    final sessionDoc = await _sessions.doc(sessionId).get();
    final participantSnapshot = await _participants(sessionId).get();

    final participants =
        participantSnapshot.docs
            .map(
              (doc) => FamilyQuizParticipantModel.fromFirestore(
                doc,
                sessionId: sessionId,
              ),
            )
            .toList()
          ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));

    return FamilyQuizSessionModel.fromFirestore(
      sessionDoc,
      participants: participants,
    );
  }
}
