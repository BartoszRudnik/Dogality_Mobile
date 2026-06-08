import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:equatable/equatable.dart';

class FamilyQuizSession extends Equatable {
  const FamilyQuizSession({
    required this.id,
    required this.code,
    required this.hostDeviceId,
    required this.status,
    required this.participantCount,
    required this.completedCount,
    required this.questionSetVersion,
    required this.createdAt,
    required this.expiresAt,
    this.result,
  });

  final String id;
  final String code;
  final String hostDeviceId;
  final FamilyQuizSessionStatus status;
  final int participantCount;
  final int completedCount;
  final String questionSetVersion;
  final DateTime createdAt;
  final DateTime expiresAt;
  final FamilyQuizResult? result;

  @override
  List<Object?> get props => [
    id,
    code,
    hostDeviceId,
    status,
    participantCount,
    completedCount,
    questionSetVersion,
    createdAt,
    expiresAt,
    result,
  ];
}

enum FamilyQuizSessionStatus {
  waiting,
  inProgress,
  analyzing,
  completed,
  expired,
}
