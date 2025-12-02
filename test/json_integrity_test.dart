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
