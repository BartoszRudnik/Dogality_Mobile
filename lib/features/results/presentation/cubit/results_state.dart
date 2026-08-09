part of 'results_cubit.dart';

abstract class ResultsState extends Equatable {
  @override
  List<Object> get props => [];
}

class ResultsInitial extends ResultsState {}

class ResultsLoading extends ResultsState {}

class ResultsLoaded extends ResultsState {
  ResultsLoaded({
    required this.matches,
    required this.userAnswers,
  });

  final List<MatchResult> matches;
  final Map<String, Object> userAnswers;

  @override
  List<Object> get props => [matches, userAnswers];
}

class ResultsError extends ResultsState {
  ResultsError(this.message);
  final String message;
}
