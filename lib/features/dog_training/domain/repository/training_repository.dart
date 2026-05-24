import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';

abstract class TrainingRepository {
  Future<List<TrainingPlan>> getTrainingPlans();
  Future<List<TrainingPlan>> getRecommendedPlans({
    required List<String> breedTags,
    required BreedSpecs breedSpecs,
  });
}
