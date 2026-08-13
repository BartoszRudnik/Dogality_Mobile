import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:equatable/equatable.dart';

class FamilyQuizSessionLookup extends Equatable {
  const FamilyQuizSessionLookup({
    required this.sessionId,
    required this.code,
    required this.status,
    required this.role,
    required this.participantId,
    required this.participantCount,
    required this.updatedAt,
    required this.expiresAt,
  });

  final String sessionId;
  final String code;
  final FamilyQuizSessionStatus status;
  final String role;
  final String participantId;
  final int participantCount;
  final DateTime updatedAt;
  final DateTime expiresAt;

  bool get isActive =>
      status == FamilyQuizSessionStatus.waiting ||
      status == FamilyQuizSessionStatus.inProgress ||
      status == FamilyQuizSessionStatus.analyzing;

  @override
  List<Object?> get props => [
    sessionId,
    code,
    status,
    role,
    participantId,
    participantCount,
    updatedAt,
    expiresAt,
  ];
}
