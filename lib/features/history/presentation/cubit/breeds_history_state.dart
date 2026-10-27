part of 'breeds_history_cubit.dart';

abstract class BreedsHistoryState extends Equatable {
  @override
  List<Object> get props => [];
}

class BreedsHistoryLoading extends BreedsHistoryState {}

class BreedsHistoryLoaded extends BreedsHistoryState {
  BreedsHistoryLoaded(this.results);
  final List<QuizResult> results;

  @override
  List<Object> get props => [results];
}

class BreedsHistoryEmpty extends BreedsHistoryState {}

class BreedsHistoryError extends BreedsHistoryState {}
