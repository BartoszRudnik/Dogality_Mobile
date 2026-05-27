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
  });

  final List<TrainingPlan> plans;
  final List<String> completedSessionIds;

  TrainingPlan? get todaysPlan => plans.isEmpty ? null : plans.first;

  @override
  List<Object?> get props => [plans, completedSessionIds];
}

class DogTrainingError extends DogTrainingState {
  const DogTrainingError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
