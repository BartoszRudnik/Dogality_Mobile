import 'package:dogality/core/services/analytics_service.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'quiz_state.dart';

class QuizCubit extends HydratedCubit<QuizState> {
  QuizCubit({required this.totalQuestions, required this.analyticsService})
    : super(const QuizState());

  final int totalQuestions;
  final AnalyticsService analyticsService;

  Future<void> selectAnswer({
    required String questionId,
    required Object answer,
  }) async {
    if (state.currentIndex == 0) {
      await analyticsService.logQuizStarted();
    }

    await analyticsService.logQuestionAnswered(
      questionId: questionId,
      answer: answer.toString(),
    );

    final updatedAnswers = Map<String, Object>.from(state.userAnswers);
    updatedAnswers[questionId] = answer;

    final isLastQuestion = state.currentIndex >= totalQuestions - 1;

    if (isLastQuestion) {
      emit(
        state.copyWith(
          userAnswers: updatedAnswers,
          status: QuizStatus.analyzing,
        ),
      );

      await Future<void>.delayed(const Duration(seconds: 2));

      emit(state.copyWith(status: QuizStatus.completed));
    } else {
      emit(
        state.copyWith(
          userAnswers: updatedAnswers,
          currentIndex: state.currentIndex + 1,
          status: QuizStatus.inProgress,
        ),
      );
    }
  }

  void goBack() {
    if (state.currentIndex > 0) {
      emit(
        state.copyWith(
          currentIndex: state.currentIndex - 1,
          status: QuizStatus.inProgress,
        ),
      );
    }
  }

  void resetQuiz() {
    emit(const QuizState());
  }

  Future<void> logQuestionViewed({
    required String questionId,
    required int questionNumber,
  }) {
    return analyticsService.logQuizQuestionViewed(
      questionId: questionId,
      questionNumber: questionNumber,
    );
  }

  Future<void> logQuizAbandoned() {
    return analyticsService.logQuizAbandoned(
      questionNumber: state.currentIndex + 1,
      answersCount: state.userAnswers.length,
    );
  }

  @override
  QuizState? fromJson(Map<String, dynamic> json) {
    try {
      return QuizState.fromMap(json);
    } on Exception catch (_) {
      return const QuizState();
    }
  }

  @override
  Map<String, dynamic>? toJson(QuizState state) {
    return state.toMap();
  }
}
