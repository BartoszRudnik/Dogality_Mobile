import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/utils/report_free_sample.dart';
import 'package:flutter_test/flutter_test.dart';

MatchResult _match({
  int energy = 3,
  int grooming = 3,
  int barking = 3,
  List<String> warnings = const [],
}) => MatchResult(
  breed: Breed(
    id: 'maltese',
    name: 'Maltese',
    apiBreedKey: 'maltese',
    specs: BreedSpecs(
      energyLevel: energy,
      size: 1,
      trainability: 4,
      barkingLevel: barking,
      groomingNeeds: grooming,
      coldTolerance: 3,
      heatTolerance: 3,
      kidsFriendly: 3,
      independenceLevel: 2,
      protectiveness: 2,
    ),
    description: '',
    tags: const [],
    imageUrlEndpoint: '',
  ),
  matchPercentage: 86,
  warnings: warnings,
);

void main() {
  test('the free sample prioritizes the known top trade-off', () {
    expect(
      reportSampleFocus(
        _match(warnings: ['Higher grooming costs', 'Activity level mismatch']),
        const {'activity_level': 1},
      ),
      ReportSampleFocus.grooming,
    );
  });

  test('the sample uses a low-activity answer with a high-energy breed', () {
    expect(
      reportSampleFocus(_match(energy: 5), const {'activity_level': 1}),
      ReportSampleFocus.activity,
    );
  });

  test('the sample uses a general question when no trade-off is indicated', () {
    expect(reportSampleFocus(_match(), const {}), ReportSampleFocus.general);
  });

  test('an older non-numeric activity answer does not crash the sample', () {
    expect(
      reportSampleFocus(_match(energy: 5), const {'activity_level': 'active'}),
      ReportSampleFocus.activity,
    );
  });
}
