import 'dart:io';

import 'package:dogality/features/history/data/local/db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'keeps existing v3 answers, explanations and scores unchanged',
    () async {
      final legacyDatabase = sqlite3.openInMemory()
        ..execute(_favoritesSchema)
        ..execute(
          "INSERT INTO quiz_history VALUES (7, 'norwich_terrier', 95, 0)",
        )
        ..execute('''
        CREATE TABLE quiz_sessions (
          id TEXT NOT NULL PRIMARY KEY,
          completed_at INTEGER NOT NULL,
          user_answers_json TEXT,
          scoring_version INTEGER NOT NULL DEFAULT 1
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
        ..execute('''
        INSERT INTO quiz_sessions VALUES ('v3', 12345, '{"q":2}', 2)
      ''')
        ..execute('''
        INSERT INTO quiz_matches VALUES
          (42, 'v3', 'norwich_terrier', 'Norwich Terrier', 'image', 97, 1,
           '["reason"]', '["warning"]')
      ''')
        ..execute('PRAGMA user_version = 3');
      final database = AppDatabase.forTesting(
        NativeDatabase.opened(legacyDatabase),
      );
      addTearDown(database.close);

      final session = await database.select(database.quizSessions).getSingle();
      final match = await database.select(database.quizMatches).getSingle();
      expect(session.userAnswersJson, '{"q":2}');
      expect(session.scoringVersion, 2);
      expect(session.completedAt.millisecondsSinceEpoch, 12345000);
      expect(match.id, 42);
      expect(match.percentage, 97);
      expect(match.imageUrl, 'image');
      expect(match.matchReasonsJson, '["reason"]');
      expect(match.warningsJson, '["warning"]');
      await _verifyHistoryWritable(database);
    },
  );

  test(
    'repairs a partially upgraded file and keeps it readable after reopening',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'dogality-history-',
      );
      final file = File('${directory.path}/history.sqlite');
      addTearDown(() => directory.delete(recursive: true));
      sqlite3.open(file.path)
        ..execute(_favoritesSchema)
        ..execute(
          "INSERT INTO quiz_history VALUES (7, 'norwich_terrier', 95, 0)",
        )
        ..execute('''
        CREATE TABLE quiz_sessions (
          id TEXT NOT NULL PRIMARY KEY,
          completed_at INTEGER NOT NULL,
          user_answers_json TEXT
        )
      ''')
        ..execute(
          "INSERT INTO quiz_sessions VALUES ('partial', 0, '{\"q\":2}')",
        )
        ..execute('PRAGMA user_version = 1')
        ..close();

      final database = AppDatabase.forTesting(
        NativeDatabase.createInBackground(file),
      );
      try {
        final results = await Future.wait([
          database.watchAllResults().first,
          database.select(database.quizSessions).watch().first,
        ]);
        expect(results.every((rows) => rows.length == 1), isTrue);
        await _verifyHistoryWritable(database);
      } finally {
        await database.close();
      }

      final reopened = AppDatabase.forTesting(
        NativeDatabase.createInBackground(file),
      );
      try {
        final session = await (reopened.select(
          reopened.quizSessions,
        )..where((row) => row.id.equals('partial'))).getSingle();
        expect(session.userAnswersJson, '{"q":2}');
        expect(session.scoringVersion, 1);
        expect(await reopened.watchAllResults().first, hasLength(2));
        final version = await reopened
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(version.read<int>('user_version'), 4);
      } finally {
        await reopened.close();
      }
    },
  );

  test('upgrades the original favorites-only v1 database', () async {
    final legacyDatabase = sqlite3.openInMemory()
      ..execute(_favoritesSchema)
      ..execute("INSERT INTO quiz_history VALUES (7, 'norwich_terrier', 95, 0)")
      ..execute('PRAGMA user_version = 1');
    final database = AppDatabase.forTesting(
      NativeDatabase.opened(legacyDatabase),
    );
    addTearDown(database.close);

    final favorites = await database.watchAllResults().first;
    expect(favorites.single.id, 7);
    expect(favorites.single.matchPercentage, 95);
    expect(await database.select(database.quizSessions).get(), isEmpty);
    await _verifyHistoryWritable(database);
  });

  test('repairs the original v2 schema without losing history', () async {
    final legacyDatabase = sqlite3.openInMemory()
      ..execute(_favoritesSchema)
      ..execute("INSERT INTO quiz_history VALUES (7, 'norwich_terrier', 95, 0)")
      ..execute('''
        CREATE TABLE quiz_sessions (
          id TEXT NOT NULL PRIMARY KEY,
          completed_at INTEGER NOT NULL
        )
      ''')
      ..execute('''
        CREATE TABLE quiz_matches (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          session_id TEXT NOT NULL REFERENCES quiz_sessions(id) ON DELETE CASCADE,
          breed_id TEXT NOT NULL,
          breed_name TEXT NOT NULL,
          image_url TEXT,
          percentage REAL NOT NULL,
          rank INTEGER NOT NULL
        )
      ''')
      ..execute("INSERT INTO quiz_sessions VALUES ('original', 0)")
      ..execute('''
        INSERT INTO quiz_matches VALUES
          (42, 'original', 'norwich_terrier', 'Norwich Terrier', NULL, 94.5, 1)
      ''')
      ..execute('PRAGMA user_version = 2');
    final database = AppDatabase.forTesting(
      NativeDatabase.opened(legacyDatabase),
    );
    addTearDown(database.close);

    final sessions = await database.select(database.quizSessions).get();
    final matches = await database.select(database.quizMatches).get();
    final favorites = await database.watchAllResults().first;
    expect(sessions.single.id, 'original');
    expect(sessions.single.scoringVersion, 1);
    expect(sessions.single.userAnswersJson, isNull);
    expect(matches.single.id, 42);
    expect(matches.single.imageUrl, isEmpty);
    expect(matches.single.matchReasonsJson, isNull);
    expect(matches.single.warningsJson, isNull);
    expect(favorites.single.id, 7);
    final stored = await database
        .customSelect('SELECT percentage FROM quiz_matches WHERE id = 42')
        .getSingle();
    expect(stored.read<double>('percentage'), 94.5);
    await _verifyHistoryWritable(database);
  });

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

const _favoritesSchema = '''
  CREATE TABLE quiz_history (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    breed_id TEXT NOT NULL,
    match_percentage INTEGER NOT NULL,
    created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP))
  )
''';

Future<void> _verifyHistoryWritable(AppDatabase database) async {
  await database
      .into(database.quizSessions)
      .insert(
        QuizSessionsCompanion.insert(
          id: 'new',
          completedAt: DateTime.utc(2026),
        ),
      );
  await database
      .into(database.quizMatches)
      .insert(
        QuizMatchesCompanion.insert(
          sessionId: 'new',
          breedId: 'norwich_terrier',
          breedName: 'Norwich Terrier',
          imageUrl: '',
          percentage: 96,
          rank: 1,
        ),
      );
  final id = await database.insertQuizResult(
    QuizHistoryCompanion.insert(
      breedId: 'norwich_terrier',
      matchPercentage: 96,
    ),
  );
  expect(id, greaterThan(7));
  expect(
    (await database.select(database.quizMatches).get()).last.percentage,
    96,
  );
}
