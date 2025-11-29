import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart'; // To się wygeneruje

class QuizHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get breedId => text()();
  IntColumn get matchPercentage => integer()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [QuizHistory])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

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
