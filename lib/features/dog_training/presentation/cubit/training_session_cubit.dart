import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'training_session_state.dart';

class TrainingSessionCubit extends Cubit<TrainingSessionState> {
  TrainingSessionCubit({
    required TrainingSession session,
    required this.onComplete,
    required AnalyticsService analyticsService,
  }) : _analyticsService = analyticsService,
       super(
         TrainingSessionState(
           session: session,
           currentStepIndex: 0,
         ),
       );

  final AnalyticsService _analyticsService;
  final Future<SessionCompletionResult> Function(
    String sessionId,
    String planCategory,
    String planId,
  )
  onComplete;

  Future<void> nextStep() async {
    if (state.currentStepIndex == 0) {
      try {
        await _analyticsService.logTrainingSessionStarted(
          sessionId: state.session.id,
          title: state.session.title,
          day: state.session.day,
        );
      } on Exception catch (_) {}
    }

    if (!state.isLastStep) {
      emit(
        state.copyWith(
          currentStepIndex: state.currentStepIndex + 1,
        ),
      );
    }
  }

  Future<void> finish(String planCategory, String planId) async {
    emit(
      state.copyWith(
        isCompleting: true,
      ),
    );

    try {
      final completionResult = await onComplete(
        state.session.id,
        planCategory,
        planId,
      );

      emit(
        state.copyWith(
          lastCompletion: completionResult,
        ),
      );

      if (completionResult.xpGained > 0) {
        try {
          await _analyticsService.logTrainingSessionCompleted(
            sessionId: state.session.id,
            title: state.session.title,
            day: state.session.day,
          );
        } on Exception catch (_) {}
      }

      emit(
        state.copyWith(
          isCompleting: false,
          isCompleted: true,
        ),
      );
    } on Exception catch (_) {
      emit(
        state.copyWith(
          isCompleting: false,
          errorMessage: 'Could not save your progress. Please try again.',
        ),
      );
    }
  }

  void clearLastCompletion() {
    emit(state.copyWith(clearLastCompletion: true));
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
