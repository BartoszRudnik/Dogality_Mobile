import 'dart:async';

import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:dogality/features/dog_training/domain/usecases/get_recommended_training_plans.dart';
import 'package:dogality/features/dog_training/domain/usecases/watch_dog.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'dog_training_state.dart';

class DogTrainingCubit extends Cubit<DogTrainingState> {
  DogTrainingCubit({
    required this.getRecommendedTrainingPlans,
    required this.watchDog,
  }) : super(const DogTrainingInitial());

  final GetRecommendedTrainingPlans getRecommendedTrainingPlans;
  final WatchDog watchDog;
  StreamSubscription<DogProfile>? _dogSubscription;

  Future<void> load({
    required String dogId,
    required List<String> breedTags,
    required BreedSpecs breedSpecs,
    required String userId,
  }) async {
    emit(const DogTrainingLoading());

    await _dogSubscription?.cancel();

    _dogSubscription = watchDog(dogId, userId).listen(
      (dog) async {
        try {
          final plans = await getRecommendedTrainingPlans(
            breedTags: breedTags,
            breedSpecs: breedSpecs,
          );
          final orderedPlans = [...plans]
            ..sort((a, b) {
              final aRank =
                  _focusPenalty(a.category, dog.trainingFocus) +
                  (a.isFree ? 0 : 1) +
                  _difficultyPenalty(a.difficulty, dog.ownerExperience) +
                  _durationPenalty(a.durationMinutes, dog.dailyTrainingMinutes);
              final bRank =
                  _focusPenalty(b.category, dog.trainingFocus) +
                  (b.isFree ? 0 : 1) +
                  _difficultyPenalty(b.difficulty, dog.ownerExperience) +
                  _durationPenalty(b.durationMinutes, dog.dailyTrainingMinutes);
              return aRank.compareTo(bRank);
            });

          emit(
            DogTrainingLoaded(
              plans: orderedPlans,
              completedSessionIds: dog.completedSessionIds,
              trainingFocus: dog.trainingFocus,
            ),
          );
        } on Exception catch (_) {
          emit(
            const DogTrainingError('Failed to load training plans.'),
          );
        }
      },
      onError: (_) {
        emit(
          const DogTrainingError('Failed to watch dog.'),
        );
      },
    );
  }

  int _difficultyPenalty(String difficulty, String? experience) {
    if (experience == 'new' && difficulty != 'beginner') return 1;
    return 0;
  }

  int _focusPenalty(String category, String? focus) {
    if (focus == null) return 0;
    final categoryMatchesFocus =
        category == focus || (focus == 'obedience' && category == 'focus');
    return categoryMatchesFocus ? 0 : 3;
  }

  int _durationPenalty(int minutes, int? dailyTrainingMinutes) {
    if (dailyTrainingMinutes != null && minutes > dailyTrainingMinutes) {
      return 1;
    }
    return 0;
  }

  @override
  Future<void> close() async {
    await _dogSubscription?.cancel();
    return super.close();
  }
}
