part of 'training_session_cubit.dart';

class TrainingSessionState extends Equatable {
  const TrainingSessionState({
    required this.session,
    required this.currentStepIndex,
    this.isCompleting = false,
    this.isCompleted = false,
    this.lastCompletion,
    this.errorMessage,
  });

  final TrainingSession session;
  final int currentStepIndex;
  final bool isCompleting;
  final bool isCompleted;
  final SessionCompletionResult? lastCompletion;
  final String? errorMessage;

  bool get isLastStep => currentStepIndex == session.steps.length - 1;
  String get currentStep => session.steps[currentStepIndex];

  TrainingSessionState copyWith({
    int? currentStepIndex,
    bool? isCompleting,
    bool? isCompleted,
    SessionCompletionResult? lastCompletion,
    bool clearLastCompletion = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrainingSessionState(
      session: session,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      isCompleting: isCompleting ?? this.isCompleting,
      isCompleted: isCompleted ?? this.isCompleted,
      lastCompletion: clearLastCompletion
          ? null
          : lastCompletion ?? this.lastCompletion,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    session,
    currentStepIndex,
    isCompleting,
    isCompleted,
    lastCompletion,
    errorMessage,
  ];
}
