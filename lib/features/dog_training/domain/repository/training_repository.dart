import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';

abstract class TrainingRepository {
  Future<List<TrainingPlan>> getTrainingPlans();
  Future<List<TrainingPlan>> getRecommendedPlans({
    required List<String> breedTags,
    required Map<String, int> breedSpecs,
  });
}
