import 'package:dogality/features/history/data/local/db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'migrates a version 1 quiz history database without losing sessions',
    () async {
      final legacyDatabase = sqlite3.openInMemory()
        ..execute('''
          CREATE TABLE quiz_sessions (
            id TEXT NOT NULL PRIMARY KEY,
            completed_at INTEGER NOT NULL
          )
        ''')
        ..execute('''
          CREATE TABLE quiz_matches (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            session_id TEXT NOT NULL,
            breed_id TEXT NOT NULL,
            breed_name TEXT NOT NULL,
            image_url TEXT NOT NULL,
            percentage INTEGER NOT NULL,
            rank INTEGER NOT NULL
          )
        ''')
        ..execute("INSERT INTO quiz_sessions VALUES ('session-1', 0)")
        ..execute('PRAGMA user_version = 1');

      final database = AppDatabase.forTesting(
        NativeDatabase.opened(legacyDatabase),
      );
      addTearDown(database.close);

      final columns = await database
          .customSelect('PRAGMA table_info(quiz_sessions)')
          .get();
      final columnNames = columns
          .map((row) => row.read<String>('name'))
          .toSet();

      expect(columnNames, contains('user_answers_json'));
      expect(columnNames, contains('scoring_version'));
      expect(
        await database
            .customSelect("SELECT id FROM quiz_sessions WHERE id = 'session-1'")
            .getSingle(),
        isNotNull,
      );
      final legacyScore = await database
          .customSelect(
            "SELECT scoring_version FROM quiz_sessions WHERE id = 'session-1'",
          )
          .getSingle();
      expect(legacyScore.read<int>('scoring_version'), 1);
    },
  );

  test(
    'version 2 sessions retain their score and default to scoring v1',
    () async {
      final legacyDatabase = sqlite3.openInMemory()
        ..execute('''
        CREATE TABLE quiz_sessions (
          id TEXT NOT NULL PRIMARY KEY,
          completed_at INTEGER NOT NULL,
          user_answers_json TEXT
        )
      ''')
        ..execute('''
        CREATE TABLE quiz_matches (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          session_id TEXT NOT NULL,
          breed_id TEXT NOT NULL,
          breed_name TEXT NOT NULL,
          image_url TEXT NOT NULL,
          percentage INTEGER NOT NULL,
          rank INTEGER NOT NULL,
          match_reasons_json TEXT,
          warnings_json TEXT
        )
      ''')
        ..execute("INSERT INTO quiz_sessions VALUES ('old', 0, '{}')")
        ..execute(
          "INSERT INTO quiz_matches VALUES (1, 'old', 'breed-1', 'Breed', '', 94, 1, '[]', '[]')",
        )
        ..execute('PRAGMA user_version = 2');

      final database = AppDatabase.forTesting(
        NativeDatabase.opened(legacyDatabase),
      );
      addTearDown(database.close);

      final session = await database
          .customSelect(
            "SELECT scoring_version FROM quiz_sessions WHERE id = 'old'",
          )
          .getSingle();
      final match = await database
          .customSelect(
            "SELECT percentage FROM quiz_matches WHERE session_id = 'old'",
          )
          .getSingle();
      expect(session.read<int>('scoring_version'), 1);
      expect(match.read<int>('percentage'), 94);
    },
  );
}
