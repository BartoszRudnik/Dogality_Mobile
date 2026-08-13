import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:equatable/equatable.dart';

class FamilyQuizSession extends Equatable {
  const FamilyQuizSession({
    required this.id,
    required this.code,
    required this.hostDeviceId,
    required this.status,
    required this.questionSetVersion,
    required this.participants,
    required this.createdAt,
    required this.expiresAt,
    this.joiningClosed = false,
    this.result,
    this.currentParticipantId,
    this.currentParticipantIsHost,
  });

  final String id;
  final String code;
  final String hostDeviceId;
  final FamilyQuizSessionStatus status;
  final String questionSetVersion;
  final List<FamilyQuizParticipant> participants;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool joiningClosed;
  final FamilyQuizResult? result;
  final String? currentParticipantId;
  final bool? currentParticipantIsHost;

  int get participantCount => participants.length;

  int get completedCount =>
      participants.where((participant) => participant.isCompleted).length;

  bool get isCompleted => status == FamilyQuizSessionStatus.completed;

  bool get isExpired => status == FamilyQuizSessionStatus.expired;

  bool get isAnalyzing => status == FamilyQuizSessionStatus.analyzing;

  bool get canGenerateResults =>
      participants.isNotEmpty &&
      participants.every((participant) => participant.isCompleted);

  FamilyQuizSession copyWith({
    String? id,
    String? code,
    String? hostDeviceId,
    FamilyQuizSessionStatus? status,
    String? questionSetVersion,
    List<FamilyQuizParticipant>? participants,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? joiningClosed,
    FamilyQuizResult? result,
    String? currentParticipantId,
    bool? currentParticipantIsHost,
    bool clearResult = false,
  }) {
    return FamilyQuizSession(
      id: id ?? this.id,
      code: code ?? this.code,
      hostDeviceId: hostDeviceId ?? this.hostDeviceId,
      status: status ?? this.status,
      questionSetVersion: questionSetVersion ?? this.questionSetVersion,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      joiningClosed: joiningClosed ?? this.joiningClosed,
      result: clearResult ? null : result ?? this.result,
      currentParticipantId: currentParticipantId ?? this.currentParticipantId,
      currentParticipantIsHost:
          currentParticipantIsHost ?? this.currentParticipantIsHost,
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    hostDeviceId,
    status,
    questionSetVersion,
    participants,
    createdAt,
    expiresAt,
    joiningClosed,
    result,
    currentParticipantId,
    currentParticipantIsHost,
  ];
}
