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
  }) {
    if (state.status == QuizStatus.completed || isClosed) {
      return Future<void>.value();
    }
    if (state.currentIndex == 0) {
      analyticsService.logQuizStarted().ignore();
    }

    analyticsService
        .logQuestionAnswered(
          questionId: questionId,
        )
        .ignore();

    final updatedAnswers = Map<String, Object>.from(state.userAnswers);
    updatedAnswers[questionId] = answer;
    analyticsService
        .logMascotJourney(
          event: 'profile_completion_changed',
          source: 'solo_quiz',
          answeredCount: updatedAnswers.length,
          totalQuestions: totalQuestions,
        )
        .ignore();

    final isLastQuestion = state.currentIndex >= totalQuestions - 1;

    if (isLastQuestion) {
      emit(
        state.copyWith(
          userAnswers: updatedAnswers,
          status: QuizStatus.completed,
        ),
      );
    } else {
      emit(
        state.copyWith(
          userAnswers: updatedAnswers,
          currentIndex: state.currentIndex + 1,
          status: QuizStatus.inProgress,
        ),
      );
    }
    return Future<void>.value();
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
      final restored = QuizState.fromMap(json);
      // Older clients persisted a decorative analyzing delay. Resume at the
      // last question instead of leaving that checkpoint on a loading screen.
      return restored.isAnalyzing || restored.isCompleted
          ? restored.copyWith(status: QuizStatus.inProgress)
          : restored;
    } on Exception catch (_) {
      return const QuizState();
    }
  }

  @override
  Map<String, dynamic>? toJson(QuizState state) {
    return state.toMap();
  }
}
