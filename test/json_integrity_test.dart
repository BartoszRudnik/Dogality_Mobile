import 'dart:convert';
import 'dart:io';

import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('breeds_data.json integrity check', () async {
    final file = File('assets/json/breeds_data.json');

    expect(
      file.existsSync(),
      isTrue,
      reason: 'File not found! Check path.',
    );

    final jsonString = await file.readAsString();
    final jsonData = jsonDecode(jsonString) as List<dynamic>;

    expect(jsonData.isNotEmpty, isTrue, reason: 'JSON array is empty!');

    for (var i = 0; i < jsonData.length; i++) {
      final jsonItem = jsonData[i];
      final breed = jsonItem as Map<String, dynamic>;
      final breedName = breed['name'] as String? ?? 'Unknown (Index $i)';

      expect(
        breed['id'],
        isA<String>(),
        reason: 'Missing ID in $breedName',
      );
      expect(
        breed['name'],
        isA<String>(),
        reason: 'Missing Name in $breedName',
      );
      expect(
        breed['description'],
        isA<String>(),
        reason: 'Missing Desc in $breedName',
      );

      if (breed.containsKey('tags')) {
        expect(
          breed['tags'],
          isA<List<dynamic>>(),
          reason: 'Tags not a list in $breedName',
        );
      }

      final specs = breed['specs'] as Map<String, dynamic>;

      expect(
        specs,
        isA<Map<String, dynamic>>(),
        reason: 'Missing specs object in $breedName',
      );

      _checkRange(specs['energy_level'], 'energy_level', breedName);
      _checkRange(specs['size'], 'size', breedName);
      _checkRange(specs['trainability'], 'trainability', breedName);
      _checkRange(
        specs['independence_level'],
        'independence_level',
        breedName,
      );
      _checkRange(specs['kids_friendly'], 'kids_friendly', breedName);
      _checkRange(specs['barking_level'], 'barking_level', breedName);
      _checkRange(specs['grooming_needs'], 'grooming_needs', breedName);
      _checkRange(specs['cold_tolerance'], 'cold_tolerance', breedName);
      _checkRange(specs['heat_tolerance'], 'heat_tolerance', breedName);
    }
  });

  test('localized breed catalogs cover every base breed', () async {
    final baseBreeds =
        jsonDecode(
              await File('assets/json/breeds_data.json').readAsString(),
            )
            as List<dynamic>;
    final baseIds = baseBreeds
        .cast<Map<String, dynamic>>()
        .map((breed) => breed['id'] as String)
        .toSet();
    final baseDescriptions = {
      for (final breed in baseBreeds.cast<Map<String, dynamic>>())
        breed['id'] as String: breed['description'] as String,
    };

    for (final locale in const ['es', 'fr', 'de', 'pl']) {
      final catalogFile = File('assets/i18n/breeds/$locale.json');
      expect(
        catalogFile.existsSync(),
        isTrue,
        reason: 'Missing $locale catalog',
      );

      final catalog = Map<String, dynamic>.from(
        jsonDecode(await catalogFile.readAsString()) as Map,
      );
      expect(catalog.keys.toSet(), baseIds, reason: '$locale catalog IDs');

      for (final entry in catalog.entries) {
        final content = Map<String, dynamic>.from(entry.value as Map);
        expect(content['name'], isA<String>(), reason: '$locale:${entry.key}');
        expect(
          (content['name'] as String).trim(),
          isNotEmpty,
          reason: '$locale:${entry.key} name',
        );
        expect(
          content['description'],
          isA<String>(),
          reason: '$locale:${entry.key}',
        );
        expect(
          (content['description'] as String).trim(),
          isNotEmpty,
          reason: '$locale:${entry.key} description',
        );
        expect(
          content['description'],
          isNot(baseDescriptions[entry.key]),
          reason:
              '$locale:${entry.key} description must not silently fall back '
              'to the English catalog',
        );
        expect(
          content['search_aliases'],
          isA<List<dynamic>>(),
          reason: '$locale:${entry.key} aliases',
        );
      }
    }
  });

  test('localized ARB catalogs match the English message keys', () async {
    final english = Map<String, dynamic>.from(
      jsonDecode(await File('lib/l10n/app_en.arb').readAsString()) as Map,
    );
    final englishMessageKeys = english.keys
        .where((key) => !key.startsWith('@'))
        .toSet();

    for (final locale in const ['es', 'fr', 'de', 'pl']) {
      final file = File('lib/l10n/app_$locale.arb');
      expect(file.existsSync(), isTrue, reason: 'Missing $locale ARB catalog');

      final catalog = Map<String, dynamic>.from(
        jsonDecode(await file.readAsString()) as Map,
      );
      final messageKeys = catalog.keys
          .where((key) => !key.startsWith('@'))
          .toSet();
      expect(messageKeys, englishMessageKeys, reason: '$locale message keys');

      for (final key in englishMessageKeys) {
        final translation = catalog[key];
        expect(translation, isA<String>(), reason: '$locale:$key type');
        expect(
          (translation as String).trim(),
          isNotEmpty,
          reason: '$locale:$key must not be empty',
        );
      }
    }
  });

  test('ARB messages do not show literal newline escape sequences', () async {
    for (final locale in const ['en', 'es', 'fr', 'de', 'pl']) {
      final catalog = Map<String, dynamic>.from(
        jsonDecode(await File('lib/l10n/app_$locale.arb').readAsString())
            as Map,
      );
      for (final entry in catalog.entries) {
        if (entry.key.startsWith('@') || entry.value is! String) continue;
        expect(
          (entry.value as String).contains(r'\n'),
          isFalse,
          reason: '$locale:${entry.key} contains a literal backslash-n',
        );
      }
    }
  });

  test(
    'localized quiz catalogs cover every question and answer value',
    () async {
      final questionIds = quizQuestions
          .map((question) => question['id'] as String)
          .toSet();

      for (final locale in const ['de', 'es', 'fr', 'pl']) {
        final file = File('assets/i18n/quiz/$locale.json');
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Missing $locale quiz catalog',
        );
        final catalog = Map<String, dynamic>.from(
          jsonDecode(await file.readAsString()) as Map,
        );
        expect(
          catalog.keys.toSet(),
          questionIds,
          reason: '$locale question IDs',
        );

        for (final question in quizQuestions) {
          final id = question['id'] as String;
          final translation = Map<String, dynamic>.from(catalog[id] as Map);
          expect((translation['title'] as String).trim(), isNotEmpty);
          final options = Map<String, dynamic>.from(
            translation['options'] as Map,
          );
          final expectedOptionValues = (question['options'] as List)
              .map((option) => (option as Map)['value'].toString())
              .toSet();
          expect(
            options.keys.toSet(),
            expectedOptionValues,
            reason: '$locale:$id answer values',
          );
          for (final label in options.values) {
            expect(label, isA<String>(), reason: '$locale:$id label type');
            expect((label as String).trim(), isNotEmpty);
          }
        }
      }
    },
  );

  test('training_plans.json integrity check', () async {
    final file = File('assets/json/training_plans.json');

    expect(file.existsSync(), isTrue, reason: 'Training plans file not found.');

    final jsonData =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final plans = jsonData['plans'] as List<dynamic>;

    expect(plans, isNotEmpty, reason: 'Training plan list is empty.');

    final ids = <String>{};
    for (final item in plans) {
      final plan = item as Map<String, dynamic>;
      final id = plan['id'] as String;

      expect(ids.add(id), isTrue, reason: 'Duplicate training plan ID: $id');
      expect(plan['title'], isA<String>());
      expect(plan['description'], isA<String>());
      expect(plan['isFree'], isA<bool>());
      expect(plan['sessions'], isA<List<dynamic>>());

      final sessions = plan['sessions'] as List<dynamic>;
      expect(sessions, isNotEmpty, reason: '$id has no training sessions.');

      for (final session in sessions) {
        final value = session as Map<String, dynamic>;
        expect(value['id'], isA<String>());
        expect(value['day'], isA<int>());
        expect(value['title'], isA<String>());
        expect(value['tip'], isA<String>());
        expect(value['steps'], isA<List<dynamic>>());
        expect(value['steps'], isNotEmpty);
      }
    }

    for (final planId in const [
      'leash_pulling_basic',
      'recall_basic',
      'focus_basic',
      'quiet_home_basics',
      'confidence_basics',
    ]) {
      final plan = plans.cast<Map<String, dynamic>>().firstWhere(
        (plan) => plan['id'] == planId,
      );
      final days = (plan['sessions'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map((session) => session['day'] as int)
          .toList();

      expect(days, List<int>.generate(7, (index) => index + 1));
    }
  });

  test(
    'localized training entries preserve base session step counts',
    () async {
      final base =
          jsonDecode(
                await File('assets/json/training_plans.json').readAsString(),
              )
              as Map<String, dynamic>;
      final plansById = {
        for (final plan in (base['plans'] as List<dynamic>))
          (plan as Map<String, dynamic>)['id'] as String:
              Map<String, dynamic>.from(plan),
      };

      for (final locale in const ['es', 'fr', 'de', 'pl']) {
        final catalog = Map<String, dynamic>.from(
          jsonDecode(
                await File('assets/i18n/training/$locale.json').readAsString(),
              )
              as Map,
        );
        for (final entry in catalog.entries) {
          final plan = plansById[entry.key];
          expect(
            plan,
            isNotNull,
            reason: '$locale has unknown plan ${entry.key}',
          );
          final localized = Map<String, dynamic>.from(entry.value as Map);
          final baseSessions = {
            for (final session in plan!['sessions'] as List<dynamic>)
              (session as Map<String, dynamic>)['id'] as String:
                  Map<String, dynamic>.from(session),
          };
          final localizedSessions = localized['sessions'];
          if (localizedSessions is! Map) continue;

          for (final session in localizedSessions.entries) {
            final baseSession = baseSessions[session.key];
            expect(
              baseSession,
              isNotNull,
              reason: '$locale:${entry.key} has unknown session ${session.key}',
            );
            final translated = Map<String, dynamic>.from(session.value as Map);
            final steps = translated['steps'];
            expect(
              steps,
              isA<List<dynamic>>(),
              reason: '$locale:${session.key}',
            );
            expect(
              (steps as List<dynamic>).length,
              (baseSession!['steps'] as List<dynamic>).length,
              reason: '$locale:${session.key} step count',
            );
            expect(
              steps.every((step) => step is String && step.trim().isNotEmpty),
              isTrue,
              reason: '$locale:${session.key} blank step',
            );
          }
        }
      }
    },
  );

  test(
    'completed training catalogs fully cover every base plan and session',
    () async {
      final base = Map<String, dynamic>.from(
        jsonDecode(await File('assets/json/training_plans.json').readAsString())
            as Map,
      );
      final basePlans = (base['plans'] as List<dynamic>)
          .cast<Map<String, dynamic>>();

      for (final locale in const ['de', 'es', 'fr', 'pl']) {
        final localized = Map<String, dynamic>.from(
          jsonDecode(
                await File('assets/i18n/training/$locale.json').readAsString(),
              )
              as Map,
        );
        expect(
          localized.keys.toSet(),
          basePlans.map((plan) => plan['id'] as String).toSet(),
        );
        for (final plan in basePlans) {
          final id = plan['id'] as String;
          final translation = Map<String, dynamic>.from(localized[id] as Map);
          expect((translation['title'] as String).trim(), isNotEmpty);
          expect((translation['description'] as String).trim(), isNotEmpty);
          expect(
            translation['title'],
            isNot(plan['title']),
            reason: '$locale:$id plan title must not fall back to English',
          );
          expect(
            translation['description'],
            isNot(plan['description']),
            reason:
                '$locale:$id plan description must not fall back to English',
          );
          final sessions = Map<String, dynamic>.from(
            translation['sessions'] as Map,
          );
          final baseSessions = (plan['sessions'] as List<dynamic>)
              .cast<Map<String, dynamic>>();
          expect(
            sessions.keys.toSet(),
            baseSessions.map((session) => session['id'] as String).toSet(),
            reason: '$locale:$id session IDs',
          );
          for (final session in baseSessions) {
            final sessionId = session['id'] as String;
            final content = Map<String, dynamic>.from(
              sessions[sessionId] as Map,
            );
            expect((content['title'] as String).trim(), isNotEmpty);
            expect((content['tip'] as String).trim(), isNotEmpty);
            expect(
              content['title'],
              isNot(session['title']),
              reason:
                  '$locale:$sessionId session title must not fall back to '
                  'English',
            );
            expect(
              content['tip'],
              isNot(session['tip']),
              reason:
                  '$locale:$sessionId session tip must not fall back to '
                  'English',
            );
            final steps = content['steps'] as List<dynamic>;
            expect(steps.length, (session['steps'] as List<dynamic>).length);
            expect(
              steps.every((step) => step is String && step.trim().isNotEmpty),
              isTrue,
            );
            expect(
              steps,
              isNot(session['steps']),
              reason:
                  '$locale:$sessionId training steps must not silently fall '
                  'back to English',
            );
          }
        }
      }
    },
  );
}

void _checkRange(dynamic value, String fieldName, String breedName) {
  expect(value, isNotNull, reason: '$fieldName is NULL in $breedName');
  expect(
    value,
    isA<int>(),
    reason: '$fieldName is not INT in $breedName (Got: $value)',
  );
  expect(
    value,
    inInclusiveRange(1, 5),
    reason: '$fieldName out of range (1-5) in $breedName (Got: $value)',
  );
}
