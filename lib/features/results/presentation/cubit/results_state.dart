part of 'results_cubit.dart';

abstract class ResultsState extends Equatable {
  @override
  List<Object> get props => [];
}

class ResultsInitial extends ResultsState {}

class ResultsLoading extends ResultsState {}

class ResultsLoaded extends ResultsState {
  final List<MatchResult> matches;
  ResultsLoaded(this.matches);

  @override
  List<Object> get props => [matches];
}

class ResultsError extends ResultsState {
  final String message;
  ResultsError(this.message);
}
