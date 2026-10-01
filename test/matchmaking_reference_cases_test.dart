import 'dart:convert';
import 'dart:io';

import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:dogality/features/results/domain/services/matching_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fixture =
      jsonDecode(
            File(
              'test/fixtures/matchmaking_reference_cases.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final baseAnswers = Map<String, Object>.from(
    fixture['baseAnswers'] as Map<String, dynamic>,
  );
  final baseSpecs = Map<String, dynamic>.from(
    fixture['baseSpecs'] as Map<String, dynamic>,
  );

  Breed breed(String id, Map<String, dynamic> overrides) {
    final specs = {...baseSpecs, ...overrides};
    return Breed(
      id: id,
      name: id,
      apiBreedKey: id,
      specs: BreedSpecs(
        energyLevel: specs['energy_level'] as int,
        size: specs['size'] as int,
        trainability: specs['trainability'] as int,
        barkingLevel: specs['barking_level'] as int,
        groomingNeeds: specs['grooming_needs'] as int,
        coldTolerance: specs['cold_tolerance'] as int,
        heatTolerance: specs['heat_tolerance'] as int,
        kidsFriendly: specs['kids_friendly'] as int,
        independenceLevel: specs['independence_level'] as int,
        protectiveness: specs['protectiveness'] as int,
        hypoallergenic: specs['hypoallergenic'] as bool,
      ),
      description: '',
      tags: const [],
      imageUrlEndpoint: '',
    );
  }

  for (final rawCase in fixture['cases'] as List<dynamic>) {
    final scenario = Map<String, dynamic>.from(rawCase as Map);
    if (!(scenario['engines'] as List<dynamic>).contains('solo')) continue;

    test('solo reference: ${scenario['id']}', () {
      final answers = {
        ...baseAnswers,
        ...Map<String, Object>.from(scenario['answers'] as Map),
      };
      final preferred = breed(
        'a-preferred',
        Map<String, dynamic>.from(scenario['preferred'] as Map),
      );
      final lessSuitable = breed(
        'z-less-suitable',
        Map<String, dynamic>.from(scenario['lessSuitable'] as Map),
      );

      final results = MatchingEngine().findMatches(
        [lessSuitable, preferred],
        answers,
      );

      expect(results.first.breed.id, preferred.id);
      if (scenario['excluded'] == true) {
        expect(results.map((result) => result.breed.id), [preferred.id]);
      } else if (scenario['soloTie'] == true) {
        expect(results, hasLength(2));
        expect(results.first.matchPercentage, results.last.matchPercentage);
      } else {
        expect(results, hasLength(2));
        expect(
          results.first.matchPercentage,
          greaterThan(results.last.matchPercentage),
        );
      }
    });
  }

  test('equal solo scores are stable without artificially changing them', () {
    final first = breed('a-first', const {});
    final second = breed('b-second', const {});
    final results = MatchingEngine().findMatches(
      [second, first],
      baseAnswers,
    );

    expect(results.map((result) => result.breed.id), ['a-first', 'b-second']);
    expect(results.first.matchPercentage, results.last.matchPercentage);
    expect(results.first.matchPercentage, 100);
  });

  test('solo ties use stable IDs rather than localized display names', () {
    final first = breed('a-first', const {});
    final second = breed('b-second', const {});
    final translatedFirst = Breed(
      id: first.id,
      name: 'Zulu',
      apiBreedKey: first.apiBreedKey,
      specs: first.specs,
      description: first.description,
      tags: first.tags,
      imageUrlEndpoint: first.imageUrlEndpoint,
    );
    final translatedSecond = Breed(
      id: second.id,
      name: 'Alpha',
      apiBreedKey: second.apiBreedKey,
      specs: second.specs,
      description: second.description,
      tags: second.tags,
      imageUrlEndpoint: second.imageUrlEndpoint,
    );
    final results = MatchingEngine().findMatches(
      [translatedSecond, translatedFirst],
      baseAnswers,
    );

    expect(results.map((result) => result.breed.id), ['a-first', 'b-second']);
  });
}
