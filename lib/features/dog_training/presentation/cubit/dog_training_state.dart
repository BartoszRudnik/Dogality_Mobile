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

  int completedIn(TrainingPlan plan) => plan.sessions
      .where((session) => completedSessionIds.contains(session.id))
      .length;

  bool isPlanCompleted(TrainingPlan plan) =>
      plan.sessions.isNotEmpty && completedIn(plan) == plan.sessions.length;

  TrainingPlan? get completedFreePlan {
    for (final plan in plans) {
      if (plan.isFree && isPlanCompleted(plan)) return plan;
    }
    return null;
  }

  TrainingPlan? get todaysPlan {
    // Keep an in-progress plan ahead of new recommendations, including when
    // the user reopens the app after completing several days.
    for (final plan in plans) {
      final completed = completedIn(plan);
      if (completed > 0 && completed < plan.sessions.length) return plan;
    }

    // A new dog always gets a complete free success before the paid path.
    for (final plan in plans) {
      if (plan.isFree && !isPlanCompleted(plan)) return plan;
    }

    for (final plan in plans) {
      if (!isPlanCompleted(plan)) return plan;
    }

    return plans.isEmpty ? null : plans.first;
  }

  TrainingSession? get nextSession {
    final plan = todaysPlan;
    if (plan == null || plan.sessions.isEmpty) return null;
    for (final session in plan.sessions) {
      if (!completedSessionIds.contains(session.id)) return session;
    }
    return null;
  }

  int get completedDaysInActivePlan =>
      todaysPlan == null ? 0 : completedIn(todaysPlan!);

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
