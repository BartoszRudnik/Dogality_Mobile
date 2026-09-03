import 'dart:convert';
import 'dart:io';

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
          content['search_aliases'],
          isA<List<dynamic>>(),
          reason: '$locale:${entry.key} aliases',
        );
      }
    }
  });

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
