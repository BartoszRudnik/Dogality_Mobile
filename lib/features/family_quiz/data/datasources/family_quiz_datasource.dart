import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_participant_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_result_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_session_lookup_model.dart';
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

  Stream<List<FamilyQuizSessionLookupModel>> watchActiveSessions({
    required String userId,
  });

  Stream<List<FamilyQuizSessionLookupModel>> watchPastSessions({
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

  @override
  Future<FamilyQuizSessionModel> createSession({
    required String hostDeviceId,
    required String hostDisplayName,
    required String questionSetVersion,
  }) async {
    final response = await _functions.httpsCallable('createFamilyQuizSession').call<Map<String, dynamic>>({
      'deviceId': hostDeviceId,
      'displayName': hostDisplayName,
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
    return _sessions.doc(sessionId).snapshots().map((sessionDoc) {
      return FamilyQuizSessionModel.fromFirestore(
        sessionDoc,
        participants: _parseParticipants(
          sessionId: sessionId,
          rawParticipants: sessionDoc.data()?['participants'],
        ),
      );
    });
  }

  @override
  Stream<List<FamilyQuizSessionLookupModel>> watchActiveSessions({
    required String userId,
  }) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('familyQuizSessions')
        .where('status', whereIn: const ['lobby', 'in_progress', 'analyzing'])
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(FamilyQuizSessionLookupModel.fromFirestore)
              .where((session) => session.expiresAt.isAfter(DateTime.now()))
              .toList(growable: false),
        );
  }

  @override
  Stream<List<FamilyQuizSessionLookupModel>> watchPastSessions({
    required String userId,
  }) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('familyQuizSessions')
        .where('status', isEqualTo: 'completed')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(FamilyQuizSessionLookupModel.fromFirestore).toList(growable: false),
        );
  }

  @override
  Future<void> submitAnswers({
    required String sessionId,
    required String participantId,
    required String deviceId,
    required Map<String, dynamic> answers,
  }) async {
    await _functions.httpsCallable('completeFamilyQuizParticipant').call<Map<String, dynamic>>({
      'sessionId': sessionId,
      'participantId': participantId,
      'deviceId': deviceId,
      'answers': answers,
    });
  }

  @override
  Future<void> markParticipantStarted({
    required String sessionId,
    required String participantId,
  }) async {
    return;
  }

  @override
  Future<void> markParticipantCompleted({
    required String sessionId,
    required String participantId,
  }) async {
    return;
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

    return FamilyQuizSessionModel.fromFirestore(
      sessionDoc,
      participants: _parseParticipants(
        sessionId: sessionId,
        rawParticipants: sessionDoc.data()?['participants'],
      ),
    );
  }

  List<FamilyQuizParticipantModel> _parseParticipants({
    required String sessionId,
    required dynamic rawParticipants,
  }) {
    if (rawParticipants is! List) {
      return const [];
    }

    return rawParticipants
        .whereType<Map<String, dynamic>>()
        .map(
          (participant) => FamilyQuizParticipantModel.fromMap(
            Map<String, dynamic>.from(participant),
            sessionId: sessionId,
          ),
        )
        .toList(growable: false);
  }
}
