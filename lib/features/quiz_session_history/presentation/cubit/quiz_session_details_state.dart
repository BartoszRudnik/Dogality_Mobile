part of 'quiz_session_details_cubit.dart';

abstract class QuizSessionDetailsState {}

class QuizSessionDetailsLoading extends QuizSessionDetailsState {}

class QuizSessionDetailsLoaded extends QuizSessionDetailsState {
  QuizSessionDetailsLoaded(this.session);

  final QuizSession session;
}

class QuizSessionDetailsError extends QuizSessionDetailsState {
  QuizSessionDetailsError(this.message);

  final String message;
}
