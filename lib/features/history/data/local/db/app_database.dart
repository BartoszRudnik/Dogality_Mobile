import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class QuizHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get breedId => text()();
  IntColumn get matchPercentage => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class QuizSessions extends Table {
  TextColumn get id => text()();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get userAnswersJson => text().nullable()();
  IntColumn get scoringVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

class QuizMatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId =>
      text().references(QuizSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get breedId => text()();
  TextColumn get breedName => text()();
  TextColumn get imageUrl => text()();
  IntColumn get percentage => integer()();
  IntColumn get rank => integer()();
  TextColumn get matchReasonsJson => text().nullable()();
  TextColumn get warningsJson => text().nullable()();
}

@DriftDatabase(tables: [QuizHistory, QuizSessions, QuizMatches])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) => transaction(() async {
      // Early releases reused schema numbers for different table shapes.
      // A failed old migration can also leave some columns already added.
      // Inspect the actual schema rather than assuming what a version contains.
      for (final table in allTables) {
        final columns = await customSelect(
          'PRAGMA table_info("${table.actualTableName}")',
        ).get();
        if (columns.isEmpty) {
          await m.createTable(table);
          continue;
        }

        final names = columns.map((row) => row.read<String>('name')).toSet();
        final additions = switch (table.actualTableName) {
          'quiz_sessions' => [
            quizSessions.userAnswersJson,
            quizSessions.scoringVersion,
          ],
          'quiz_matches' => [
            quizMatches.matchReasonsJson,
            quizMatches.warningsJson,
          ],
          _ => <GeneratedColumn<Object>>[],
        };
        for (final column in additions) {
          if (!names.contains(column.$name)) {
            await m.addColumn(table, column);
          }
        }
      }

      // The original quiz_matches schema allowed a missing image. The current
      // model requires a string, even though history uses the local catalogue.
      // Keep the rows and their original scores, IDs, answers and timestamps.
      await customStatement(
        "UPDATE quiz_matches SET image_url = '' WHERE image_url IS NULL",
      );
    }),
  );

  Future<int> insertQuizResult(QuizHistoryCompanion entry) {
    return into(quizHistory).insert(entry);
  }

  Stream<List<QuizHistoryData>> watchAllResults() {
    return (select(quizHistory)..orderBy([
          (t) => OrderingTerm(
            expression: t.createdAt,
            mode: OrderingMode.desc,
          ),
        ]))
        .watch();
  }

  Future<int> deleteResult(int id) {
    return (delete(quizHistory)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteAllResults() {
    return delete(quizHistory).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'dogality.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
