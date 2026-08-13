import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session_lookup.dart';

class FamilyQuizSessionLookupModel extends FamilyQuizSessionLookup {
  const FamilyQuizSessionLookupModel({
    required super.sessionId,
    required super.code,
    required super.status,
    required super.role,
    required super.participantId,
    required super.participantCount,
    required super.updatedAt,
    required super.expiresAt,
  });

  factory FamilyQuizSessionLookupModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};

    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.now();
    }

    return FamilyQuizSessionLookupModel(
      sessionId: data['sessionId'] as String? ?? doc.id,
      code: data['code'] as String? ?? '',
      status: _statusFromString(data['status'] as String?),
      role: data['role'] as String? ?? 'member',
      participantId: data['participantId'] as String? ?? '',
      participantCount: data['participantCount'] as int? ?? 0,
      updatedAt: parseTimestamp(data['updatedAt']),
      expiresAt: parseTimestamp(data['expiresAt']),
    );
  }

  static FamilyQuizSessionStatus _statusFromString(String? value) {
    switch (value) {
      case 'lobby':
      case 'waiting':
        return FamilyQuizSessionStatus.waiting;
      case 'in_progress':
        return FamilyQuizSessionStatus.inProgress;
      case 'analyzing':
        return FamilyQuizSessionStatus.analyzing;
      case 'completed':
        return FamilyQuizSessionStatus.completed;
      case 'expired':
        return FamilyQuizSessionStatus.expired;
      default:
        return FamilyQuizSessionStatus.waiting;
    }
  }
}
