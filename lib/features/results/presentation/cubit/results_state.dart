part of 'results_cubit.dart';

abstract class ResultsState extends Equatable {
  @override
  List<Object> get props => [];
}

class ResultsInitial extends ResultsState {}

class ResultsLoading extends ResultsState {}

class ResultsLoaded extends ResultsState {
  ResultsLoaded(this.matches);
  final List<MatchResult> matches;

  @override
  List<Object> get props => [matches];
}

class ResultsError extends ResultsState {
  ResultsError(this.message);
  final String message;
}
