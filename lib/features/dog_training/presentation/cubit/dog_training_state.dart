part of 'dog_training_cubit.dart';

abstract class DogTrainingState extends Equatable {
  const DogTrainingState();

  @override
  List<Object?> get props => [];
}

class DogTrainingInitial extends DogTrainingState {
  const DogTrainingInitial();
}

class DogTrainingLoading extends DogTrainingState {
  const DogTrainingLoading();
}

class DogTrainingLoaded extends DogTrainingState {
  const DogTrainingLoaded({
    required this.plans,
    required this.completedSessionIds,
    this.trainingFocus,
  });

  final List<TrainingPlan> plans;
  final List<String> completedSessionIds;
  final String? trainingFocus;

  TrainingPlan? get todaysPlan {
    for (final plan in plans) {
      final hasIncompleteSession = plan.sessions.any(
        (session) => !completedSessionIds.contains(session.id),
      );
      if (hasIncompleteSession) return plan;
    }

    return plans.isEmpty ? null : plans.first;
  }

  TrainingSession? get nextSession {
    final plan = todaysPlan;
    if (plan == null || plan.sessions.isEmpty) return null;
    for (final session in plan.sessions) {
      if (!completedSessionIds.contains(session.id)) return session;
    }
    return plan.sessions.first;
  }

  int get completedDaysInActivePlan =>
      todaysPlan?.sessions
          .where((session) => completedSessionIds.contains(session.id))
          .length ??
      0;

  bool get activePlanCompleted =>
      todaysPlan != null &&
      completedDaysInActivePlan == todaysPlan!.sessions.length;

  @override
  List<Object?> get props => [plans, completedSessionIds, trainingFocus];
}

class DogTrainingError extends DogTrainingState {
  const DogTrainingError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
