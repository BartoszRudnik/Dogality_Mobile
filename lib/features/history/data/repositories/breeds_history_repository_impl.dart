import 'package:dogality/features/history/data/local/db/app_database.dart';
import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/history/domain/repositories/breeds_history_repository.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:drift/drift.dart';

class BreedsHistoryRepositoryImpl implements BreedsHistoryRepository {
  BreedsHistoryRepositoryImpl({
    required AppDatabase db,
    required BreedsRepository breedsRepository,
  }) : _db = db,
       _breedsRepository = breedsRepository;

  final AppDatabase _db;
  final BreedsRepository _breedsRepository;

  @override
  Future<int> saveResult(QuizResult result) {
    final entry = QuizHistoryCompanion(
      breedId: Value(result.topMatchBreed.id),
      matchPercentage: Value(result.matchPercentage),
      createdAt: Value(result.date),
    );

    return _db.insertQuizResult(entry);
  }

  @override
  Stream<List<QuizResult>> watchHistory() {
    return _db.watchAllResults().asyncMap((dbList) async {
      final domainList = <QuizResult>[];

      for (final row in dbList) {
        final breed = await _breedsRepository.getBreedById(row.breedId);

        if (breed != null) {
          domainList.add(
            QuizResult(
              id: row.id,
              date: row.createdAt,
              matchPercentage: row.matchPercentage,
              topMatchBreed: breed,
            ),
          );
        }
      }

      return domainList;
    });
  }

  @override
  Future<void> deleteResult(int id) {
    return _db.deleteResult(id);
  }

  @override
  Future<void> clearAll() async {
    await _db.deleteAllResults();
  }
}
