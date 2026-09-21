import 'package:dogality/features/dog_training/data/datasources/training_local_datasource.dart';
import 'package:dogality/features/dog_training/data/models/training_plan_model.dart';
import 'package:dogality/features/dog_training/data/repository/training_repository_impl.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTrainingLocalDataSource implements TrainingLocalDataSource {
  const _FakeTrainingLocalDataSource(this.plans);

  final List<TrainingPlanModel> plans;

  @override
  String get contentLocale => 'en';

  @override
  Future<List<TrainingPlanModel>> getTrainingPlans() async => plans;
}

TrainingPlanModel _plan(String id, {List<String> tags = const ['active']}) =>
    TrainingPlanModel(
      id: id,
      title: id,
      category: 'recall',
      difficulty: 'beginner',
      durationMinutes: 5,
      emoji: '🐾',
      description: '',
      targetBreedTags: tags,
      targetBreedSpecsMin: const {},
      targetBreedSpecsMax: const {},
      isFree: true,
      sessions: const [],
    );

void main() {
  test('returns a starter library for a mixed breed with no tags', () async {
    final plans = List.generate(6, (index) => _plan('plan_$index'));
    final repository = TrainingRepositoryImpl(
      localDataSource: _FakeTrainingLocalDataSource(plans),
    );

    final recommendations = await repository.getRecommendedPlans(
      breedTags: const [],
      breedSpecs: const BreedSpecs(
        energyLevel: 3,
        size: 3,
        trainability: 3,
        barkingLevel: 3,
        groomingNeeds: 3,
        coldTolerance: 3,
        heatTolerance: 3,
        kidsFriendly: 3,
        independenceLevel: 3,
        protectiveness: 3,
      ),
    );

    expect(recommendations, hasLength(plans.length));
    expect(
      recommendations.map((plan) => plan.id),
      plans.map((plan) => plan.id),
    );
  });
}
