import 'package:dogality/features/quiz/models/breed.dart';
import 'package:dogality/features/quiz/models/breed_specs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Breed', () {
    Breed createSubject({
      String id = 'test-id',
      String name = 'Test Breed',
      String apiBreedKey = 'test-breed-key',
      BreedSpecs specs = const BreedSpecs(
        energyLevel: 3,
        size: 3,
        trainability: 3,
        barkingLevel: 3,
        groomingNeeds: 3,
        coldTolerance: 3,
        heatTolerance: 3,
        kidsFriendly: 3,
        independenceLevel: 3,
      ),
      String description = 'Test description',
      List<String> tags = const ['tag1', 'tag2'],
    }) {
      return Breed(
        id: id,
        name: name,
        apiBreedKey: apiBreedKey,
        specs: specs,
        description: description,
        tags: tags,
      );
    }

    test('supports value equality', () {
      expect(createSubject(), equals(createSubject()));
    });

    test('props are correct', () {
      final subject = createSubject();
      expect(
        subject.props,
        equals([
          subject.id,
          subject.name,
          subject.apiBreedKey,
          subject.specs,
          subject.description,
          subject.tags,
        ]),
      );
    });

    group('imageUrlEndpoint', () {
      test('returns correct URL based on apiBreedKey', () {
        final subject = createSubject(apiBreedKey: 'husky');
        expect(
          subject.imageUrlEndpoint,
          equals('https://dog.ceo/api/breed/husky/images/random'),
        );
      });

      test('handles empty apiBreedKey gracefully', () {
        final subject = createSubject(apiBreedKey: '');
        expect(
          subject.imageUrlEndpoint,
          equals('https://dog.ceo/api/breed//images/random'),
        );
      });
    });

    group('copyWith', () {
      test('returns same object if no params passed', () {
        final subject = createSubject();
        expect(subject.copyWith(), equals(subject));
      });

      test('returns object with updated name and nested specs', () {
        final subject = createSubject();
        final newSpecs = subject.specs.copyWith(energyLevel: 1);

        final result = subject.copyWith(name: 'New Name', specs: newSpecs);

        expect(result.name, equals('New Name'));
        expect(result.specs, equals(newSpecs));

        expect(result.id, equals(subject.id));
      });
    });

    group('fromJson', () {
      test('works correctly with full valid JSON', () {
        final json = {
          'id': 'golden_retriever',
          'name': 'Golden Retriever',
          'api_breed_key': 'retriever-golden',
          'description': 'Friendly dog',
          'tags': ['friendly', 'smart'],
          'specs': {'energy_level': 5},
        };

        final result = Breed.fromJson(json);

        expect(result.id, equals('golden_retriever'));
        expect(result.apiBreedKey, equals('retriever-golden'));
        expect(result.specs.energyLevel, equals(5));
        expect(result.tags, equals(['friendly', 'smart']));
      });

      test('fallback logic: uses "id" when "api_breed_key" is missing', () {
        final json = {'id': 'beagle'};

        final result = Breed.fromJson(json);

        expect(result.apiBreedKey, equals('beagle'));
      });

      test(
        'fallback logic: defaults to empty string if both keys missing',
        () {
          final json = <String, dynamic>{};
          final result = Breed.fromJson(json);
          expect(result.apiBreedKey, isEmpty);
        },
      );

      test('handles null "specs" by creating default BreedSpecs', () {
        final json = {'id': 'unknown', 'specs': null};

        final result = Breed.fromJson(json);

        expect(result.specs, isA<BreedSpecs>());
        expect(result.specs.energyLevel, equals(3));
      });

      test('handles "tags" safely (null list, dynamic types)', () {
        final json = {
          'tags': [1, 'dog', true],
        };

        final result = Breed.fromJson(json);

        expect(result.tags, equals(['1', 'dog', 'true']));
      });

      test('handles null "tags" by returning empty list', () {
        final json = {'tags': null};
        final result = Breed.fromJson(json);
        expect(result.tags, isEmpty);
      });
    });

    group('toJson', () {
      test('returns correct map structure', () {
        final subject = createSubject(
          tags: ['a', 'b'],
          specs: const BreedSpecs(
            energyLevel: 5,
            size: 5,
            trainability: 5,
            barkingLevel: 5,
            groomingNeeds: 5,
            coldTolerance: 5,
            heatTolerance: 5,
            kidsFriendly: 5,
            independenceLevel: 5,
          ),
        );

        final json = subject.toJson();

        expect(json['id'], equals('test-id'));
        expect(json['tags'], equals(['a', 'b']));

        expect(json['specs'], isA<Map<String, dynamic>>());
        expect((json['specs'] as Map)['energy_level'], equals(5));
      });
    });
  });
}
