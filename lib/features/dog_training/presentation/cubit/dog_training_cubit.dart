import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/dog_training/domain/usecases/get_recommended_training_plans.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'dog_training_state.dart';

class DogTrainingCubit extends Cubit<DogTrainingState> {
  DogTrainingCubit({
    required GetRecommendedTrainingPlans getRecommendedTrainingPlans,
  }) : _getRecommendedTrainingPlans = getRecommendedTrainingPlans,
       super(
         const DogTrainingInitial(),
       );

  final GetRecommendedTrainingPlans _getRecommendedTrainingPlans;

  Future<void> load({
    required List<String> breedTags,
    required BreedSpecs breedSpecs,
    required List<String> completedSessionIds,
  }) async {
    emit(
      const DogTrainingLoading(),
    );

    try {
      final plans = await _getRecommendedTrainingPlans(
        breedTags: breedTags,
        breedSpecs: breedSpecs,
      );

      emit(
        DogTrainingLoaded(
          plans: plans,
          completedSessionIds: completedSessionIds,
        ),
      );
    } on Exception catch (_) {
      emit(
        const DogTrainingError('Failed to load training plans.'),
      );
    }
  }
}
