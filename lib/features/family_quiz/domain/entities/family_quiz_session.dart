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
    this.result,
  });

  final String id;
  final String code;
  final String hostDeviceId;
  final FamilyQuizSessionStatus status;
  final String questionSetVersion;
  final List<FamilyQuizParticipant> participants;
  final DateTime createdAt;
  final DateTime expiresAt;
  final FamilyQuizResult? result;

  int get participantCount => participants.length;

  int get completedCount => participants.where((participant) => participant.isCompleted).length;

  bool get isCompleted => status == FamilyQuizSessionStatus.completed;

  bool get isExpired => status == FamilyQuizSessionStatus.expired;

  bool get isAnalyzing => status == FamilyQuizSessionStatus.analyzing;

  bool get canGenerateResults =>
      participants.isNotEmpty && participants.every((participant) => participant.isCompleted);

  FamilyQuizParticipant? participantByDeviceId(String deviceId) {
    try {
      return participants.firstWhere(
        (participant) => participant.deviceId == deviceId,
      );
    } on Exception catch (_) {
      return null;
    }
  }

  FamilyQuizSession copyWith({
    String? id,
    String? code,
    String? hostDeviceId,
    FamilyQuizSessionStatus? status,
    String? questionSetVersion,
    List<FamilyQuizParticipant>? participants,
    DateTime? createdAt,
    DateTime? expiresAt,
    FamilyQuizResult? result,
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
      result: clearResult ? null : result ?? this.result,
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
    result,
  ];
}
