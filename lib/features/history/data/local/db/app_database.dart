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
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(quizSessions, quizSessions.userAnswersJson);
        await m.addColumn(quizMatches, quizMatches.matchReasonsJson);
        await m.addColumn(quizMatches, quizMatches.warningsJson);
      }
      if (from < 3) {
        await m.addColumn(quizSessions, quizSessions.scoringVersion);
      }
    },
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
