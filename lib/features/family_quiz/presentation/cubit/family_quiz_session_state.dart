part of 'family_quiz_session_cubit.dart';

enum FamilyQuizSessionRole { host, participant }

sealed class FamilyQuizSessionState extends Equatable {
  const FamilyQuizSessionState();
}

final class FamilyQuizSessionIdle extends FamilyQuizSessionState {
  const FamilyQuizSessionIdle();

  @override
  List<Object?> get props => [];
}

final class FamilyQuizSessionLoading extends FamilyQuizSessionState {
  const FamilyQuizSessionLoading();

  @override
  List<Object?> get props => [];
}

final class FamilyQuizSessionLobby extends FamilyQuizSessionState {
  const FamilyQuizSessionLobby({
    required this.session,
    required this.participantId,
    required this.role,
    this.isUpdatingJoining = false,
  });

  final FamilyQuizSession session;
  final String participantId;
  final FamilyQuizSessionRole role;
  final bool isUpdatingJoining;

  FamilyQuizSessionLobby copyWith({
    FamilyQuizSession? session,
    bool? isUpdatingJoining,
  }) {
    return FamilyQuizSessionLobby(
      session: session ?? this.session,
      participantId: participantId,
      role: role,
      isUpdatingJoining: isUpdatingJoining ?? this.isUpdatingJoining,
    );
  }

  FamilyQuizParticipant? get currentParticipant {
    try {
      return session.participants.firstWhere(
        (participant) => participant.id == participantId,
      );
    } on Exception catch (_) {
      return null;
    }
  }

  bool get canStartQuiz {
    final participant = currentParticipant;

    return participant != null &&
        participant.status == FamilyQuizParticipantStatus.joined &&
        session.participants.isNotEmpty &&
        (session.status == FamilyQuizSessionStatus.waiting ||
            session.status == FamilyQuizSessionStatus.inProgress);
  }

  @override
  List<Object?> get props => [session, participantId, role, isUpdatingJoining];
}

final class FamilyQuizSessionInProgress extends FamilyQuizSessionState {
  const FamilyQuizSessionInProgress({
    required this.session,
    required this.participantId,
    required this.role,
    required this.currentQuestionIndex,
    required this.answers,
    required this.questionIds,
  });

  final FamilyQuizSession session;
  final String participantId;
  final FamilyQuizSessionRole role;
  final int currentQuestionIndex;
  final Map<String, dynamic> answers;
  final List<String> questionIds;

  int get totalQuestions => questionIds.length;

  double get progress =>
      totalQuestions > 0 ? currentQuestionIndex / totalQuestions : 0;

  bool get isLastQuestion => currentQuestionIndex >= totalQuestions - 1;

  FamilyQuizSessionInProgress copyWith({
    FamilyQuizSession? session,
    int? currentQuestionIndex,
    Map<String, dynamic>? answers,
    List<String>? questionIds,
  }) {
    return FamilyQuizSessionInProgress(
      session: session ?? this.session,
      participantId: participantId,
      role: role,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      questionIds: questionIds ?? this.questionIds,
    );
  }

  @override
  List<Object?> get props => [
    session,
    participantId,
    role,
    currentQuestionIndex,
    answers,
    questionIds,
  ];
}

final class FamilyQuizSessionWaitingForOthers extends FamilyQuizSessionState {
  const FamilyQuizSessionWaitingForOthers({
    required this.session,
    required this.participantId,
    required this.role,
    this.isUpdatingJoining = false,
  });

  final FamilyQuizSession session;
  final String participantId;
  final FamilyQuizSessionRole role;
  final bool isUpdatingJoining;

  FamilyQuizSessionWaitingForOthers copyWith({
    FamilyQuizSession? session,
    bool? isUpdatingJoining,
  }) {
    return FamilyQuizSessionWaitingForOthers(
      session: session ?? this.session,
      participantId: participantId,
      role: role,
      isUpdatingJoining: isUpdatingJoining ?? this.isUpdatingJoining,
    );
  }

  int get completedCount => session.participants
      .where((p) => p.status == FamilyQuizParticipantStatus.completed)
      .length;

  int get totalCount => session.participants.length;

  @override
  List<Object?> get props => [session, participantId, role, isUpdatingJoining];
}

final class FamilyQuizSessionAnalyzing extends FamilyQuizSessionState {
  const FamilyQuizSessionAnalyzing({
    required this.session,
    required this.participantId,
    required this.role,
  });

  final FamilyQuizSession session;
  final String participantId;
  final FamilyQuizSessionRole role;

  @override
  List<Object?> get props => [session, participantId, role];
}

final class FamilyQuizSessionCompleted extends FamilyQuizSessionState {
  const FamilyQuizSessionCompleted({
    required this.session,
    required this.participantId,
    required this.role,
    required this.result,
  });

  final FamilyQuizSession session;
  final String participantId;
  final FamilyQuizSessionRole role;
  final FamilyQuizResult result;

  @override
  List<Object?> get props => [session, participantId, role, result];
}

final class FamilyQuizSessionExpired extends FamilyQuizSessionState {
  const FamilyQuizSessionExpired();

  @override
  List<Object?> get props => [];
}

final class FamilyQuizSessionError extends FamilyQuizSessionState {
  const FamilyQuizSessionError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
