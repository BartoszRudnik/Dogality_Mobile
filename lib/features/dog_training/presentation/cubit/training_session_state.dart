part of 'training_session_cubit.dart';

class TrainingSessionState extends Equatable {
  const TrainingSessionState({
    required this.session,
    required this.currentStepIndex,
    this.isCompleting = false,
    this.isCompleted = false,
    this.lastCompletion,
  });

  final TrainingSession session;
  final int currentStepIndex;
  final bool isCompleting;
  final bool isCompleted;
  final SessionCompletionResult? lastCompletion;

  bool get isLastStep => currentStepIndex == session.steps.length - 1;
  String get currentStep => session.steps[currentStepIndex];

  TrainingSessionState copyWith({
    int? currentStepIndex,
    bool? isCompleting,
    bool? isCompleted,
    SessionCompletionResult? lastCompletion,
  }) {
    return TrainingSessionState(
      session: session,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      isCompleting: isCompleting ?? this.isCompleting,
      isCompleted: isCompleted ?? this.isCompleted,
      lastCompletion: lastCompletion,
    );
  }

  @override
  List<Object?> get props => [
    session,
    currentStepIndex,
    isCompleting,
    isCompleted,
    lastCompletion,
  ];
}
