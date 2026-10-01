import 'package:dogality/features/history/data/local/db/app_database.dart'
    hide QuizSession;
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source.dart';
import 'package:dogality/features/quiz/data/models/breed_model.dart';
import 'package:dogality/features/quiz/data/models/breed_specs_model.dart';
import 'package:dogality/features/quiz_session_history/data/repositories/quiz_session_history_repository_impl.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestBreedsSource implements BreedsLocalDataSource {
  _TestBreedsSource(this.breed);

  final BreedModel breed;

  @override
  String get contentLocale => 'en';

  @override
  Future<List<BreedModel>> loadBreeds() async => [breed];
}

void main() {
  test(
    'new solo sessions store scoring v2 without changing their score',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      const breed = BreedModel(
        id: 'breed-1',
        name: 'Breed',
        apiBreedKey: 'breed-1',
        specs: BreedSpecsModel(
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
        description: '',
        tags: [],
        imageUrlEndpoint: '',
      );
      final repository = QuizSessionHistoryRepositoryImpl(
        db: database,
        breedsLocalDataSource: _TestBreedsSource(breed),
      );

      await repository.saveSession(
        QuizSession(
          id: 'session-2',
          completedAt: DateTime(2026),
          scoringVersion: 2,
          matches: const [QuizMatch(breed: breed, percentage: 91, rank: 1)],
        ),
      );

      final restored = await repository.getSessionDetails('session-2');
      expect(restored?.scoringVersion, 2);
      expect(restored?.matches.single.percentage, 91);
      final history = await repository.watchHistory().first;
      expect(history.single.scoringVersion, 2);
    },
  );
}
