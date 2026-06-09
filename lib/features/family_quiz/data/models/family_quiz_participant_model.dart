import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant.dart';

class FamilyQuizParticipantModel extends FamilyQuizParticipant {
  const FamilyQuizParticipantModel({
    required super.id,
    required super.sessionId,
    required super.deviceId,
    required super.displayName,
    required super.status,
    required super.answers,
    required super.joinedAt,
    super.startedAt,
    super.completedAt,
  });

  factory FamilyQuizParticipantModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String sessionId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};

    return FamilyQuizParticipantModel(
      id: doc.id,
      sessionId: sessionId,
      deviceId: data['device_id'] as String? ?? '',
      displayName: data['display_name'] as String? ?? '',
      status: _statusFromString(data['status'] as String?),
      answers: Map<String, dynamic>.from(
        data['answers'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
      joinedAt: (data['joined_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      startedAt: (data['started_at'] as Timestamp?)?.toDate(),
      completedAt: (data['completed_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'device_id': deviceId,
      'display_name': displayName,
      'status': _statusToString(status),
      'answers': answers,
      'joined_at': Timestamp.fromDate(joinedAt),
      'started_at': startedAt == null ? null : Timestamp.fromDate(startedAt!),
      'completed_at': completedAt == null ? null : Timestamp.fromDate(completedAt!),
    };
  }

  static FamilyQuizParticipantStatus _statusFromString(String? value) {
    switch (value) {
      case 'started':
        return FamilyQuizParticipantStatus.started;
      case 'completed':
        return FamilyQuizParticipantStatus.completed;
      case 'joined':
      default:
        return FamilyQuizParticipantStatus.joined;
    }
  }

  static String _statusToString(FamilyQuizParticipantStatus status) {
    switch (status) {
      case FamilyQuizParticipantStatus.joined:
        return 'joined';
      case FamilyQuizParticipantStatus.started:
        return 'started';
      case FamilyQuizParticipantStatus.completed:
        return 'completed';
    }
  }
}
