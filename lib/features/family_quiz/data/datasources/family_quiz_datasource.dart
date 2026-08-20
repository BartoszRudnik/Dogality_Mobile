import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_participant_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_participant_progress_model.dart';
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
    required int currentQuestionIndex,
    required int questionCount,
  });

  Future<void> markParticipantStarted({
    required String sessionId,
    required String participantId,
  });

  Future<FamilyQuizParticipantProgressModel> getParticipantProgress({
    required String sessionId,
    required String participantId,
  });

  Future<FamilyQuizResultModel> getResults({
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

class FamilyQuizRemoteDataSourceImpl implements FamilyQuizRemoteDataSource {
  FamilyQuizRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseFunctions functions,
  }) : _firestore = firestore,
       _functions = functions;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  CollectionReference<Map<String, dynamic>> get _sessions =>
      _firestore.collection('family_quiz_sessions');

  @override
  Future<FamilyQuizSessionModel> createSession({
    required String hostDeviceId,
    required String hostDisplayName,
    required String questionSetVersion,
  }) async {
    final response = await _functions
        .httpsCallable('createFamilyQuizSession')
        .call<Map<String, dynamic>>({
          'displayName': hostDisplayName,
          'questionSetVersion': questionSetVersion,
        });

    final sessionId = response.data['sessionId'] as String;
    return _fetchSession(
      sessionId,
      currentParticipantId: response.data['participantId'] as String?,
      currentParticipantIsHost: response.data['role'] == 'host',
    );
  }

  @override
  Future<FamilyQuizSessionModel> joinSession({
    required String sessionCode,
    required String deviceId,
    required String displayName,
  }) async {
    final response = await _functions
        .httpsCallable('joinFamilyQuizSession')
        .call<Map<String, dynamic>>({
          'sessionCode': sessionCode,
          'displayName': displayName,
        });

    final sessionId = response.data['sessionId'] as String;
    return _fetchSession(
      sessionId,
      currentParticipantId: response.data['participantId'] as String?,
      currentParticipantIsHost: response.data['role'] == 'host',
    );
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
          (snapshot) => snapshot.docs
              .map(FamilyQuizSessionLookupModel.fromFirestore)
              .toList(growable: false),
        );
  }

  @override
  Future<void> submitAnswers({
    required String sessionId,
    required String participantId,
    required String deviceId,
    required Map<String, dynamic> answers,
    required int currentQuestionIndex,
    required int questionCount,
  }) async {
    await _functions
        .httpsCallable(
          currentQuestionIndex >= questionCount
              ? 'completeFamilyQuizParticipant'
              : 'saveFamilyQuizProgress',
        )
        .call<Map<String, dynamic>>({
          'sessionId': sessionId,
          'participantId': participantId,
          'answers': answers,
          'currentQuestionIndex': currentQuestionIndex,
          'questionCount': questionCount,
        });
  }

  @override
  Future<void> markParticipantStarted({
    required String sessionId,
    required String participantId,
  }) async {
    await _functions
        .httpsCallable('startFamilyQuizParticipant')
        .call<Map<String, dynamic>>({
          'sessionId': sessionId,
          'participantId': participantId,
        });
  }

  @override
  Future<FamilyQuizParticipantProgressModel> getParticipantProgress({
    required String sessionId,
    required String participantId,
  }) async {
    final response = await _functions
        .httpsCallable('getFamilyQuizParticipantProgress')
        .call<Map<String, dynamic>>({
          'sessionId': sessionId,
          'participantId': participantId,
        });

    return FamilyQuizParticipantProgressModel.fromMap(response.data);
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

  @override
  Future<void> closeJoining({required String sessionId}) async {
    await _functions
        .httpsCallable('closeFamilyQuizJoining')
        .call<Map<String, dynamic>>({
          'sessionId': sessionId,
        });
  }

  @override
  Future<void> reopenJoining({required String sessionId}) async {
    await _functions
        .httpsCallable('reopenFamilyQuizJoining')
        .call<Map<String, dynamic>>({
          'sessionId': sessionId,
        });
  }

  @override
  Future<void> removeParticipant({
    required String sessionId,
    required String participantId,
  }) async {
    await _functions
        .httpsCallable('removeFamilyQuizParticipant')
        .call<Map<String, dynamic>>({
          'sessionId': sessionId,
          'participantId': participantId,
        });
  }

  @override
  Future<void> generateWithCompletedAnswers({required String sessionId}) async {
    await _functions
        .httpsCallable('generateFamilyQuizWithCompletedAnswers')
        .call<Map<String, dynamic>>({'sessionId': sessionId});
  }

  Future<FamilyQuizSessionModel> _fetchSession(
    String sessionId, {
    String? currentParticipantId,
    bool? currentParticipantIsHost,
  }) async {
    final sessionDoc = await _sessions.doc(sessionId).get();

    final session = FamilyQuizSessionModel.fromFirestore(
      sessionDoc,
      participants: _parseParticipants(
        sessionId: sessionId,
        rawParticipants: sessionDoc.data()?['participants'],
      ),
    );

    return FamilyQuizSessionModel(
      id: session.id,
      code: session.code,
      hostDeviceId: session.hostDeviceId,
      status: session.status,
      questionSetVersion: session.questionSetVersion,
      participants: session.participants,
      createdAt: session.createdAt,
      expiresAt: session.expiresAt,
      joiningClosed: session.joiningClosed,
      result: session.result,
      currentParticipantId: currentParticipantId,
      currentParticipantIsHost: currentParticipantIsHost,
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
