import 'dart:async';

import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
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

          emit(
            DogTrainingLoaded(
              plans: plans,
              completedSessionIds: dog.completedSessionIds,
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

  @override
  Future<void> close() async {
    await _dogSubscription?.cancel();
    return super.close();
  }
}
