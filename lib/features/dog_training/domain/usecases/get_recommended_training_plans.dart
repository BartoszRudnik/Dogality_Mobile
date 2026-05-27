import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/dog_training/domain/repository/training_repository.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';

class GetRecommendedTrainingPlans {
  const GetRecommendedTrainingPlans({
    required TrainingRepository repository,
  }) : _repository = repository;

  final TrainingRepository _repository;

  Future<List<TrainingPlan>> call({
    required List<String> breedTags,
    required BreedSpecs breedSpecs,
  }) {
    return _repository.getRecommendedPlans(
      breedTags: breedTags,
      breedSpecs: breedSpecs,
    );
  }
}
