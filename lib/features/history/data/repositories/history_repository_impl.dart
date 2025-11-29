import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:drift/drift.dart';

import '../../domain/entities/quiz_result.dart';
import '../../domain/repositories/history_repository.dart';
import '../local/db/app_database.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final AppDatabase _db;
  final BreedsRepository _breedsRepository;

  HistoryRepositoryImpl({
    required AppDatabase db,
    required BreedsRepository breedsRepository,
  }) : _db = db,
       _breedsRepository = breedsRepository;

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
