import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dogality/features/dog_training/data/models/training_plan_model.dart';
import 'package:dogality/features/dog_training/domain/repository/training_repository.dart';
import 'package:dogality/features/dog_training/domain/usecases/get_recommended_training_plans.dart';
import 'package:dogality/features/dog_training/domain/usecases/watch_dog.dart';
import 'package:dogality/features/dog_training/presentation/cubit/dog_training_cubit.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _TrainingRepository extends Mock implements TrainingRepository {}

class _DogRepository extends Mock implements DogProfileRepository {}

const _specs = BreedSpecs(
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
);

Future<List<TrainingPlanModel>> _plans() async {
  final catalog =
      jsonDecode(
            await File('assets/json/training_plans.json').readAsString(),
          )
          as Map<String, dynamic>;
  final plans = (catalog['plans'] as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .map(TrainingPlanModel.fromJson)
      .toList();
  return [
    plans.firstWhere((plan) => plan.id == 'calm_greetings'),
    plans.firstWhere((plan) => plan.id == 'leash_pulling_basic'),
  ];
}

DogProfile _dog(List<String> completedIds) => DogProfile(
  id: 'dog-1',
  userId: 'user-1',
  breedId: 'breed-1',
  breedName: 'Breed',
  name: 'Luna',
  createdAt: DateTime(2026),
  breedImageEndpointUrl: '',
  completedSessionIds: completedIds,
);

void main() {
  late StreamController<DogProfile> dogs;
  late DogTrainingCubit cubit;

  setUp(() async {
    dogs = StreamController<DogProfile>.broadcast();
    final trainingRepository = _TrainingRepository();
    final dogRepository = _DogRepository();
    when(
      () => trainingRepository.getRecommendedPlans(
        breedTags: const ['active'],
        breedSpecs: _specs,
      ),
    ).thenAnswer((_) => _plans());
    when(
      () => dogRepository.watchDog('dog-1', 'user-1'),
    ).thenAnswer((_) => dogs.stream);
    cubit = DogTrainingCubit(
      getRecommendedTrainingPlans: GetRecommendedTrainingPlans(
        repository: trainingRepository,
      ),
      watchDog: WatchDog(repository: dogRepository),
    );
    await cubit.load(
      dogId: 'dog-1',
      breedTags: const ['active'],
      breedSpecs: _specs,
      userId: 'user-1',
    );
  });

  tearDown(() async {
    await cubit.close();
    await dogs.close();
  });

  Future<DogTrainingLoaded> update(List<String> completedIds) {
    final next = cubit.stream
        .firstWhere((state) => state is DogTrainingLoaded)
        .then((state) => state as DogTrainingLoaded);
    dogs.add(_dog(completedIds));
    return next;
  }

  test(
    'starts a full free routine before an unowned Premium routine',
    () async {
      final state = await update([]);
      expect(state.todaysPlan?.id, 'leash_pulling_basic');
      expect(state.nextSession?.id, 'leash_001');
      expect(state.completedFreePlan, isNull);
      expect(state.completedDaysInActivePlan, 0);
    },
  );

  test('resumes the next unfinished day after a new dog snapshot', () async {
    await update([]);
    final state = await update(['leash_001', 'leash_002', 'leash_003']);
    expect(state.todaysPlan?.id, 'leash_pulling_basic');
    expect(state.nextSession?.id, 'leash_004');
    expect(state.completedDaysInActivePlan, 3);
  });

  test(
    'legacy out-of-order and duplicate progress fills gaps without reset',
    () async {
      final state = await update([
        'leash_001',
        'leash_003',
        'leash_003',
        'retired_session',
      ]);
      expect(state.todaysPlan?.id, 'leash_pulling_basic');
      expect(state.nextSession?.id, 'leash_002');
      expect(state.completedDaysInActivePlan, 2);

      final continued = await update([
        'leash_001',
        'leash_002',
        'leash_003',
        'retired_session',
      ]);
      expect(continued.nextSession?.id, 'leash_004');
      expect(continued.completedDaysInActivePlan, 3);
    },
  );

  test(
    'completed free success precedes the Premium offer and preserves IDs',
    () async {
      final freeIds = List.generate(7, (day) => 'leash_00${day + 1}');
      final state = await update(freeIds);
      expect(state.completedFreePlan?.id, 'leash_pulling_basic');
      expect(state.todaysPlan?.id, 'calm_greetings');
      expect(state.nextSession?.id, 'greetings_001');

      final resumed = await update([
        ...freeIds,
        'greetings_001',
        'greetings_002',
        'greetings_003',
      ]);
      expect(resumed.todaysPlan?.id, 'calm_greetings');
      expect(resumed.nextSession?.id, 'greetings_004');
      expect(resumed.completedDaysInActivePlan, 3);

      final finished = await update([
        ...freeIds,
        ...List.generate(7, (day) => 'greetings_00${day + 1}'),
      ]);
      expect(finished.isPlanCompleted(finished.plans.first), isTrue);
      expect(finished.activePlanCompleted, isTrue);
      expect(finished.nextSession, isNull);
    },
  );

  test(
    'a newly expanded Premium plan resumes legacy progress through day seven',
    () async {
      final catalog =
          jsonDecode(
                await File('assets/json/training_plans.json').readAsString(),
              )
              as Map<String, dynamic>;
      final source = (catalog['plans'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .firstWhere((plan) => plan['id'] == 'separation_anxiety_intro');
      final plan = TrainingPlanModel.fromJson(source);

      final resumed = DogTrainingLoaded(
        plans: [plan],
        completedSessionIds: const [
          'separation_001',
          'separation_002',
          'separation_003',
        ],
      );
      expect(plan.sessions.length, 7);
      expect(resumed.nextSession?.id, 'separation_004');
      expect(resumed.completedDaysInActivePlan, 3);

      final finished = DogTrainingLoaded(
        plans: [plan],
        completedSessionIds: List.generate(
          7,
          (day) => 'separation_00${day + 1}',
        ),
      );
      expect(finished.isPlanCompleted(plan), isTrue);
      expect(finished.activePlanCompleted, isTrue);
      expect(finished.nextSession, isNull);
    },
  );
}
