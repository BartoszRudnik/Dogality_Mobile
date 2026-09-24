import 'package:dogality/features/history/data/local/db/app_database.dart'
    hide QuizSession;
import 'package:dogality/features/history/data/repositories/breeds_history_repository_impl.dart';
import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source.dart';
import 'package:dogality/features/quiz/data/models/breed_model.dart';
import 'package:dogality/features/quiz/data/models/breed_specs_model.dart';
import 'package:dogality/features/quiz/data/repositories/breeds_repository_impl.dart';
import 'package:dogality/features/quiz_session_history/data/repositories/quiz_session_history_repository_impl.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late _LocalizedBreedsSource source;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    source = _LocalizedBreedsSource();
  });
  tearDown(() => database.close());

  test(
    'quiz history resolves an old saved breed by ID in the current language',
    () async {
      final repository = QuizSessionHistoryRepositoryImpl(
        db: database,
        breedsLocalDataSource: source,
      );
      await repository.saveSession(
        QuizSession(
          id: 'old-session',
          completedAt: DateTime.utc(2026, 9, 23),
          matches: [
            QuizMatch(breed: source.breed, percentage: 95, rank: 1),
          ],
        ),
      );

      source.locale = 'pl';
      final details = await repository.getSessionDetails('old-session');
      final list = await repository.watchHistory().first;

      expect(details?.matches.first.breed.name, 'Terier z Norwich');
      expect(list.single.matches.first.breed.name, 'Terier z Norwich');
      final saved = await database
          .customSelect(
            "SELECT breed_name FROM quiz_matches WHERE session_id = 'old-session'",
          )
          .getSingle();
      expect(saved.read<String>('breed_name'), 'Norwich Terrier');
    },
  );

  test(
    'saved breeds use the locale-specific catalog on a new subscription',
    () async {
      final repository = BreedsHistoryRepositoryImpl(
        db: database,
        breedsRepository: BreedsRepositoryImpl(dataSource: source),
      );
      await repository.saveResult(
        QuizResult(
          date: DateTime.utc(2026, 9, 23),
          topMatchBreed: source.breed,
          matchPercentage: 95,
        ),
      );

      source.locale = 'pl';
      final result = await repository.watchHistory().first;
      expect(result.single.topMatchBreed.name, 'Terier z Norwich');
    },
  );
}

class _LocalizedBreedsSource implements BreedsLocalDataSource {
  String locale = 'en';

  BreedModel get breed => BreedModel(
    id: 'norwich_terrier',
    name: locale == 'pl' ? 'Terier z Norwich' : 'Norwich Terrier',
    apiBreedKey: 'Norwich Terrier',
    specs: const BreedSpecsModel(
      energyLevel: 3,
      size: 1,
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
    tags: const [],
    imageUrlEndpoint: '',
  );

  @override
  String get contentLocale => locale;

  @override
  Future<List<BreedModel>> loadBreeds() async => [breed];
}
