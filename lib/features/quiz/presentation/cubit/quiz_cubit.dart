import 'package:dogality/core/services/analytics_service.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'quiz_state.dart';

class QuizCubit extends HydratedCubit<QuizState> {
  final int totalQuestions;
  final AnalyticsService analyticsService;

  QuizCubit({required this.totalQuestions, required this.analyticsService})
    : super(const QuizState());

  void selectAnswer({required String questionId, required Object answer}) {
    if (state.currentIndex == 0) {
      analyticsService.logQuizStarted();
    }

    analyticsService.logQuestionAnswered(
      questionId: questionId,
      answer: answer.toString(),
    );

    final updatedAnswers = Map<String, Object>.from(state.userAnswers);
    updatedAnswers[questionId] = answer;

    final isLastQuestion = state.currentIndex >= totalQuestions - 1;

    if (isLastQuestion) {
      emit(state.copyWith(userAnswers: updatedAnswers, isCompleted: true));
    } else {
      emit(
        state.copyWith(
          userAnswers: updatedAnswers,
          currentIndex: state.currentIndex + 1,
        ),
      );
    }
  }

  void goBack() {
    if (state.currentIndex > 0) {
      emit(
        state.copyWith(
          currentIndex: state.currentIndex - 1,
          isCompleted: false,
        ),
      );
    }
  }

  void resetQuiz() {
    emit(const QuizState());
  }

  @override
  QuizState? fromJson(Map<String, dynamic> json) {
    try {
      return QuizState.fromMap(json);
    } catch (e) {
      return const QuizState();
    }
  }

  @override
  Map<String, dynamic>? toJson(QuizState state) {
    return state.toMap();
  }
}
