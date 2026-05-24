import 'package:dogality/features/dog_training/data/datasources/training_local_datasource.dart';
import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/dog_training/domain/repository/training_repository.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';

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
    required BreedSpecs breedSpecs,
  }) async {
    final plans = await localDataSource.getTrainingPlans();

    return plans.where((plan) {
      final tagMatch = plan.targetBreedTags.isEmpty || plan.targetBreedTags.any(breedTags.contains);

      final minSpecsMatch = plan.targetBreedSpecsMin.entries.every((entry) {
        final value = _readSpecValue(
          specs: breedSpecs,
          key: entry.key,
        );

        if (value == null) return false;
        return value >= entry.value;
      });

      final maxSpecsMatch = plan.targetBreedSpecsMax.entries.every((entry) {
        final value = _readSpecValue(
          specs: breedSpecs,
          key: entry.key,
        );

        if (value == null) return false;
        return value <= entry.value;
      });

      return tagMatch && minSpecsMatch && maxSpecsMatch;
    }).toList();
  }

  int? _readSpecValue({
    required BreedSpecs specs,
    required String key,
  }) {
    switch (key) {
      case 'energy_level':
        return specs.energyLevel;
      case 'size':
        return specs.size;
      case 'trainability':
        return specs.trainability;
      case 'barking_level':
        return specs.barkingLevel;
      case 'grooming_needs':
        return specs.groomingNeeds;
      case 'cold_tolerance':
        return specs.coldTolerance;
      case 'heat_tolerance':
        return specs.heatTolerance;
      case 'kids_friendly':
        return specs.kidsFriendly;
      case 'independence_level':
        return specs.independenceLevel;
      case 'protectiveness':
        return specs.protectiveness;
      case 'hypoallergenic':
        return specs.hypoallergenic ? 1 : 0;
      default:
        return null;
    }
  }
}
