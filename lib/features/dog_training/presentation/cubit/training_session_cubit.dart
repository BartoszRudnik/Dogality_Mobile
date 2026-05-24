import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'training_session_state.dart';

class TrainingSessionCubit extends Cubit<TrainingSessionState> {
  TrainingSessionCubit({
    required TrainingSession session,
    required this.onComplete,
  }) : super(
         TrainingSessionState(
           session: session,
           currentStepIndex: 0,
         ),
       );

  final Future<void> Function(String sessionId) onComplete;

  void nextStep() {
    if (!state.isLastStep) {
      emit(
        state.copyWith(
          currentStepIndex: state.currentStepIndex + 1,
        ),
      );
    }
  }

  Future<void> finish() async {
    emit(
      state.copyWith(
        isCompleting: true,
      ),
    );

    await onComplete(
      state.session.id,
    );
    
    emit(
      state.copyWith(
        isCompleting: false,
        isCompleted: true,
      ),
    );
  }
}
