import 'package:collection/collection.dart';
import 'package:dogality/features/history/data/local/db/app_database.dart' hide QuizSession;
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:drift/drift.dart';

class QuizSessionHistoryRepositoryImpl implements QuizSessionHistoryRepository {
  QuizSessionHistoryRepositoryImpl({required AppDatabase db}) : _db = db;

  final AppDatabase _db;

  @override
  Stream<List<QuizSession>> watchHistory() {
    final query =
        _db.select(_db.quizSessions).join([
          innerJoin(
            _db.quizMatches,
            _db.quizMatches.sessionId.equalsExp(_db.quizSessions.id),
          ),
        ])..orderBy([
          OrderingTerm.desc(_db.quizSessions.completedAt),
          OrderingTerm.asc(_db.quizMatches.rank),
        ]);

    return query.watch().map((rows) {
      final groupedData = rows.groupListsBy((row) {
        return row.readTable(_db.quizSessions);
      });

      return groupedData.entries.map((entry) {
        final sessionRow = entry.key;
        final matchRows = entry.value;

        final matches = matchRows.map((row) {
          final matchData = row.readTable(_db.quizMatches);

          return QuizMatch(
            breedId: matchData.breedId,
            breedName: matchData.breedName,
            imageUrl: matchData.imageUrl,
            percentage: matchData.percentage,
            rank: matchData.rank,
          );
        }).toList();

        return QuizSession(
          id: sessionRow.id,
          completedAt: sessionRow.completedAt,
          matches: matches,
        );
      }).toList();
    });
  }

  @override
  Future<QuizSession?> getSessionDetails(String sessionId) async {
    final query =
        _db.select(_db.quizSessions).join([
            innerJoin(
              _db.quizMatches,
              _db.quizMatches.sessionId.equalsExp(_db.quizSessions.id),
            ),
          ])
          ..where(_db.quizSessions.id.equals(sessionId))
          ..orderBy([OrderingTerm.asc(_db.quizMatches.rank)]);

    final rows = await query.get();

    if (rows.isEmpty) return null;

    final sessionRow = rows.first.readTable(_db.quizSessions);

    final matches = rows.map((row) {
      final matchData = row.readTable(_db.quizMatches);
      return QuizMatch(
        breedId: matchData.breedId,
        breedName: matchData.breedName,
        imageUrl: matchData.imageUrl,
        percentage: matchData.percentage,
        rank: matchData.rank,
      );
    }).toList();

    return QuizSession(
      id: sessionRow.id,
      completedAt: sessionRow.completedAt,
      matches: matches,
    );
  }

  @override
  Future<void> saveSession(QuizSession session) {
    return _db.transaction(() async {
      await _db
          .into(_db.quizSessions)
          .insert(
            QuizSessionsCompanion.insert(
              id: session.id,
              completedAt: session.completedAt,
            ),
            mode: InsertMode.replace,
          );

      await _db.batch((batch) {
        batch.insertAll(
          _db.quizMatches,
          session.matches.map(
            (m) => QuizMatchesCompanion.insert(
              sessionId: session.id,
              breedId: m.breedId,
              breedName: m.breedName,
              imageUrl: m.imageUrl,
              percentage: m.percentage,
              rank: m.rank,
            ),
          ),
          mode: InsertMode.replace,
        );
      });
    });
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    await (_db.delete(_db.quizSessions)..where((tbl) => tbl.id.equals(sessionId))).go();
  }
}
