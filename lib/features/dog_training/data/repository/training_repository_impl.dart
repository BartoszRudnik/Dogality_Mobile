import 'package:dogality/features/dog_training/data/datasources/training_local_datasource.dart';
import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/dog_training/domain/repository/training_repository.dart';

class TrainingRepositoryImpl implements TrainingRepository {
  const TrainingRepositoryImpl({
    required this.localDataSource,
  });

  final TrainingLocalDataSource localDataSource;

  @override
  Future<List<TrainingPlan>> getTrainingPlans() {
    return localDataSource.getTrainingPlans();
  }

  @override
  Future<List<TrainingPlan>> getRecommendedPlans({
    required List<String> breedTags,
    required Map<String, int> breedSpecs,
  }) async {
    final plans = await localDataSource.getTrainingPlans();

    return plans.where((plan) {
      final tagMatch = plan.targetBreedTags.isEmpty || plan.targetBreedTags.any(breedTags.contains);

      final minSpecsMatch = plan.targetBreedSpecsMin.entries.every((entry) {
        final value = breedSpecs[entry.key];
        if (value == null) return false;
        return value >= entry.value;
      });

      final maxSpecsMatch = plan.targetBreedSpecsMax.entries.every((entry) {
        final value = breedSpecs[entry.key];
        if (value == null) return false;
        return value <= entry.value;
      });

      return tagMatch && minSpecsMatch && maxSpecsMatch;
    }).toList();
  }
}
