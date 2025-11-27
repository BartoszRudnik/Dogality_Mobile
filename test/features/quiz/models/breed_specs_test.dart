import 'package:dogality/features/quiz/models/breed_specs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BreedSpecs', () {
    BreedSpecs createSubject({
      int energyLevel = 5,
      int size = 4,
      int trainability = 3,
      int barkingLevel = 2,
      int groomingNeeds = 1,
      int coldTolerance = 4,
      int heatTolerance = 4,
      int kidsFriendly = 5,
      int independenceLevel = 3,
    }) {
      return BreedSpecs(
        energyLevel: energyLevel,
        size: size,
        trainability: trainability,
        barkingLevel: barkingLevel,
        groomingNeeds: groomingNeeds,
        coldTolerance: coldTolerance,
        heatTolerance: heatTolerance,
        kidsFriendly: kidsFriendly,
        independenceLevel: independenceLevel,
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
          subject.energyLevel,
          subject.size,
          subject.trainability,
          subject.barkingLevel,
          subject.groomingNeeds,
          subject.coldTolerance,
          subject.heatTolerance,
          subject.kidsFriendly,
          subject.independenceLevel,
        ]),
      );
    });

    group('copyWith', () {
      test('returns the same object if no properties are passed', () {
        final subject = createSubject();
        expect(subject.copyWith(), equals(subject));
      });

      test('returns a new object with updated energyLevel', () {
        final subject = createSubject(energyLevel: 1);
        final expected = createSubject(energyLevel: 5);

        expect(subject.copyWith(energyLevel: 5), equals(expected));
      });

      test('returns a new object with updated multiple fields', () {
        final subject = createSubject(size: 1, trainability: 1);
        final result = subject.copyWith(size: 5, trainability: 5);

        expect(result.size, equals(5));
        expect(result.trainability, equals(5));

        expect(result.energyLevel, equals(subject.energyLevel));
      });
    });

    group('fromJson', () {
      test('works correctly with valid full JSON', () {
        final json = {
          'energy_level': 5,
          'size': 4,
          'trainability': 3,
          'barking_level': 2,
          'grooming_needs': 1,
          'cold_tolerance': 4,
          'heat_tolerance': 4,
          'kids_friendly': 5,
          'independence_level': 3,
        };

        expect(BreedSpecs.fromJson(json), equals(createSubject()));
      });

      test('uses default value (3) when keys are missing', () {
        final json = <String, dynamic>{};
        final result = BreedSpecs.fromJson(json);

        expect(result.energyLevel, equals(3));
        expect(result.size, equals(3));
        expect(result.trainability, equals(3));
      });

      test('uses default value (3) when values are null', () {
        final json = {'energy_level': null, 'size': null};
        final result = BreedSpecs.fromJson(json);

        expect(result.energyLevel, equals(3));
        expect(result.size, equals(3));
      });

      test('handles double values gracefully (casts to int)', () {
        final json = {'energy_level': 5.0, 'size': 4.8};

        final result = BreedSpecs.fromJson(json);

        expect(result.energyLevel, equals(5));
        expect(result.size, equals(4));
      });
    });

    group('toJson', () {
      test('returns correct map with snake_case keys', () {
        final subject = createSubject();
        final json = subject.toJson();

        expect(json, {
          'energy_level': 5,
          'size': 4,
          'trainability': 3,
          'barking_level': 2,
          'grooming_needs': 1,
          'cold_tolerance': 4,
          'heat_tolerance': 4,
          'kids_friendly': 5,
          'independence_level': 3,
        });
      });
    });
  });
}
