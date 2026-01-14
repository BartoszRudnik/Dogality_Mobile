part of 'quiz_session_history_cubit.dart';

sealed class QuizSessionHistoryState extends Equatable {
  const QuizSessionHistoryState();

  @override
  List<Object> get props => [];
}

final class QuizSessionHistoryLoading extends QuizSessionHistoryState {}

final class QuizSessionHistoryLoaded extends QuizSessionHistoryState {
  const QuizSessionHistoryLoaded({
    required this.quizSessions,
  });

  final List<QuizSession> quizSessions;

  @override
  List<Object> get props => [quizSessions];
}

final class QuizSessionHistoryEmpty extends QuizSessionHistoryState {}

final class QuizSessionHistoryError extends QuizSessionHistoryState {
  const QuizSessionHistoryError({
    required this.message,
  });

  final String message;

  @override
  List<Object> get props => [message];
}
