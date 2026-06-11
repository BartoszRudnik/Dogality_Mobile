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

  factory FamilyQuizParticipantModel.fromMap(
    Map<String, dynamic> data, {
    required String sessionId,
  }) {
    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.now();
    }

    return FamilyQuizParticipantModel(
      sessionId: sessionId,
      id: data['id'] as String? ?? '',
      deviceId: data['deviceId'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      status: _statusFromString(data['status'] as String?),
      joinedAt: parseTimestamp(data['joinedAt']),
      startedAt: data['startedAt'] is Timestamp ? (data['startedAt'] as Timestamp).toDate() : null,
      completedAt: data['completedAt'] is Timestamp ? (data['completedAt'] as Timestamp).toDate() : null,
      answers: Map<String, dynamic>.from(data['answers'] as Map? ?? const {}),
    );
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
}
