part of 'history_cubit.dart';

abstract class HistoryState extends Equatable {
  @override
  List<Object> get props => [];
}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {

  HistoryLoaded(this.results);
  final List<QuizResult> results;

  @override
  List<Object> get props => [results];
}

class HistoryEmpty extends HistoryState {}
