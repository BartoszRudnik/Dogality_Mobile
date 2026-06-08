import 'package:equatable/equatable.dart';

class FamilyQuizParticipant extends Equatable {
  const FamilyQuizParticipant({
    required this.id,
    required this.sessionId,
    required this.deviceId,
    required this.displayName,
    required this.status,
    required this.answers,
    required this.joinedAt,
    this.completedAt,
  });

  final String id;
  final String sessionId;
  final String deviceId;
  final String displayName;
  final FamilyQuizParticipantStatus status;
  final Map<String, dynamic> answers;
  final DateTime joinedAt;
  final DateTime? completedAt;

  @override
  List<Object?> get props => [
    id,
    sessionId,
    deviceId,
    displayName,
    status,
    answers,
    joinedAt,
    completedAt,
  ];
}

enum FamilyQuizParticipantStatus {
  joined,
  started,
  completed,
}
