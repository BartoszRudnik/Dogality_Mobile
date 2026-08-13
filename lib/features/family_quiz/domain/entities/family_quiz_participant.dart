import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:equatable/equatable.dart';

class FamilyQuizParticipant extends Equatable {
  const FamilyQuizParticipant({
    required this.id,
    required this.sessionId,
    required this.displayName,
    required this.status,
    required this.joinedAt,
    this.startedAt,
    this.completedAt,
  });

  final String id;
  final String sessionId;
  final String displayName;
  final FamilyQuizParticipantStatus status;
  final DateTime joinedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  bool get hasStarted => status != FamilyQuizParticipantStatus.joined;

  bool get isCompleted => status == FamilyQuizParticipantStatus.completed;

  FamilyQuizParticipant copyWith({
    String? id,
    String? sessionId,
    String? displayName,
    FamilyQuizParticipantStatus? status,
    DateTime? joinedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    bool clearStartedAt = false,
    bool clearCompletedAt = false,
  }) {
    return FamilyQuizParticipant(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      displayName: displayName ?? this.displayName,
      status: status ?? this.status,
      joinedAt: joinedAt ?? this.joinedAt,
      startedAt: clearStartedAt ? null : startedAt ?? this.startedAt,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    sessionId,
    displayName,
    status,
    joinedAt,
    startedAt,
    completedAt,
  ];
}
