import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_result_model.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';

class FamilyQuizSessionModel extends FamilyQuizSession {
  const FamilyQuizSessionModel({
    required super.id,
    required super.code,
    required super.hostDeviceId,
    required super.status,
    required super.questionSetVersion,
    required super.participants,
    required super.createdAt,
    required super.expiresAt,
    super.result,
  });

  factory FamilyQuizSessionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required List<FamilyQuizParticipant> participants,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    final resultMap = data['result'] as Map<String, dynamic>?;

    return FamilyQuizSessionModel(
      id: doc.id,
      code: data['code'] as String? ?? '',
      hostDeviceId: data['host_device_id'] as String? ?? '',
      status: _statusFromString(data['status'] as String?),
      questionSetVersion: data['question_set_version'] as String? ?? 'v1',
      participants: participants,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiresAt: (data['expires_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      result: resultMap == null
          ? null
          : FamilyQuizResultModel.fromMap(
              Map<String, dynamic>.from(resultMap),
            ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'code': code,
      'host_device_id': hostDeviceId,
      'status': _statusToString(status),
      'question_set_version': questionSetVersion,
      'created_at': Timestamp.fromDate(createdAt),
      'expires_at': Timestamp.fromDate(expiresAt),
      'result': result == null
          ? null
          : FamilyQuizResultModel(
              sessionId: result!.sessionId,
              participantCount: result!.participantCount,
              matches: result!.matches,
              conflicts: result!.conflicts,
              generatedAt: result!.generatedAt,
            ).toMap(),
    };
  }

  static FamilyQuizSessionStatus _statusFromString(String? value) {
    switch (value) {
      case 'in_progress':
        return FamilyQuizSessionStatus.inProgress;
      case 'analyzing':
        return FamilyQuizSessionStatus.analyzing;
      case 'completed':
        return FamilyQuizSessionStatus.completed;
      case 'expired':
        return FamilyQuizSessionStatus.expired;
      case 'waiting':
      default:
        return FamilyQuizSessionStatus.waiting;
    }
  }

  static String _statusToString(FamilyQuizSessionStatus status) {
    switch (status) {
      case FamilyQuizSessionStatus.waiting:
        return 'waiting';
      case FamilyQuizSessionStatus.inProgress:
        return 'in_progress';
      case FamilyQuizSessionStatus.analyzing:
        return 'analyzing';
      case FamilyQuizSessionStatus.completed:
        return 'completed';
      case FamilyQuizSessionStatus.expired:
        return 'expired';
    }
  }
}
