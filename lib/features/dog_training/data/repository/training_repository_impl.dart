import 'package:dogality/features/dog_training/data/datasources/training_local_datasource.dart';
import 'package:dogality/features/dog_training/data/utils/breed_specs_training_extension.dart';
import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/dog_training/domain/repository/training_repository.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';

class TrainingRepositoryImpl implements TrainingRepository {
  const TrainingRepositoryImpl({
    required this.localDataSource,
  });

  final TrainingLocalDataSource localDataSource;

  static const _minimumRecommendedPlans = 5;

  @override
  Future<List<TrainingPlan>> getTrainingPlans() {
    return localDataSource.getTrainingPlans();
  }

  @override
  Future<List<TrainingPlan>> getRecommendedPlans({
    required List<String> breedTags,
    required BreedSpecs breedSpecs,
  }) async {
    final plans = await localDataSource.getTrainingPlans();

    plans.sort((a, b) => a.isFree ? -1 : 1);

    final matchedPlans = plans.where((plan) {
      final tagMatch =
          plan.targetBreedTags.isEmpty ||
          plan.targetBreedTags.any(breedTags.contains);

      final minSpecsMatch = plan.targetBreedSpecsMin.entries.every((entry) {
        final value = breedSpecs.valueForTrainingKey(entry.key);

        if (value == null) return false;
        return value >= entry.value;
      });

      final maxSpecsMatch = plan.targetBreedSpecsMax.entries.every((entry) {
        final value = breedSpecs.valueForTrainingKey(entry.key);

        if (value == null) return false;
        return value <= entry.value;
      });

      return tagMatch && minSpecsMatch && maxSpecsMatch;
    }).toList();

    if (matchedPlans.length >= _minimumRecommendedPlans) return matchedPlans;

    // A mixed or unknown breed has no reliable tags to filter by. Returning a
    // broader starter library is more useful than presenting an empty state;
    // the active plan is still prioritised later by the user's chosen goal.
    final recommendations = <TrainingPlan>[...matchedPlans];
    for (final plan in plans) {
      if (recommendations.any((item) => item.id == plan.id)) continue;
      recommendations.add(plan);
    }

    return recommendations;
  }
}
