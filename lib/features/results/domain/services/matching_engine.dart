import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';

class MatchingEngine {
  bool _asBool(Object? v) => v == true || v == 1;

  List<MatchResult> findMatches(
    List<Breed> breeds,
    Map<String, Object> answers,
  ) {
    final results = <MatchResult>[];

    final livingSpace = answers['living_space'] as int? ?? 3;
    final activityLevel = answers['activity_level'] as int? ?? 3;
    final experience = answers['experience'] as int? ?? 3;
    final timeCommitment = answers['time_commitment'] as int? ?? 3;
    final hasKids = _asBool(answers['kids']);
    final climate = answers['climate'] as int? ?? 3;
    final noiseTolerance = answers['barking'] as int? ?? 3;
    final groomingTime = answers['grooming'] as int? ?? 3;
    final trainingPreference = answers['trainability_preference'] as int? ?? 5;
    final preferredSize = answers['dog_size'] as int? ?? 3;
    final dogRole = answers['dog_role'] as int? ?? 1;
    final budget = answers['budget'] as int? ?? 3;
    final needsHypoallergenic = _asBool(answers['hypoallergenic']);

    for (final breed in breeds) {
      final specs = breed.specs;
      final reasons = <String>[];
      final warnings = <String>[];
      var isDisqualified = false;

      if (livingSpace == 1 && specs.size >= 4) isDisqualified = true;
      if (hasKids && specs.kidsFriendly < 3) isDisqualified = true;
      if (experience == 1 && specs.trainability < 2) isDisqualified = true;
      if (needsHypoallergenic && !specs.hypoallergenic) isDisqualified = true;

      if (isDisqualified) continue;

      var penalty = 0.0;

      final energyDiff = (activityLevel - specs.energyLevel).abs();
      penalty += energyDiff * 4;
      if (energyDiff == 0) reasons.add('Perfect energy match');
      if (energyDiff >= 2) warnings.add('Activity level mismatch');

      if (livingSpace < 3 && specs.energyLevel > 4) {
        penalty += 15;
        warnings.add('Needs more space for running');
      }

      if (timeCommitment == 5 && specs.independenceLevel < 3) {
        penalty += 20;
        warnings.add('Separation anxiety risk');
      } else if (timeCommitment == 5 && specs.independenceLevel >= 4) {
        reasons.add('Independent nature');
      }

      if (climate == 1 && specs.heatTolerance < 3) {
        penalty += (3 - specs.heatTolerance) * 5;
        warnings.add('Sensitive to heat');
      }
      if (climate == 5 && specs.coldTolerance < 3) {
        penalty += (3 - specs.coldTolerance) * 5;
        warnings.add('Sensitive to cold');
      }

      if (noiseTolerance == 1 && specs.barkingLevel > 3) {
        penalty += (specs.barkingLevel - 2) * 4;
        warnings.add('Can be vocal');
      }

      if (groomingTime == 1 && specs.groomingNeeds > 3) {
        penalty += (specs.groomingNeeds - 2) * 3;
        warnings.add('High grooming needs');
      }

      final sizeDiff = (preferredSize - specs.size).abs();
      penalty += sizeDiff * 6;
      if (sizeDiff == 0) reasons.add('Ideal size');
      if (sizeDiff >= 2) warnings.add('Different size than preferred');

      if (trainingPreference == 5 && specs.trainability < 3) {
        penalty += 10;
        warnings.add('Harder to train');
      }

      if (dogRole == 5) {
        if (specs.protectiveness < 3) penalty += 10;
        if (specs.protectiveness >= 4) reasons.add('Good guardian');
      } else if (dogRole == 3) {
      } else {
        if (specs.protectiveness > 4) penalty += 5;
      }

      if (budget == 1) {
        if (specs.size >= 4) {
          penalty += 15;
          warnings.add('High food costs');
        }
        if (specs.groomingNeeds >= 4) {
          penalty += 10;
          warnings.add('High grooming costs');
        }
      }

      var finalScore = 100.0 - penalty;

      if (experience == 1 && specs.trainability >= 4) {
        finalScore += 5.0;
        reasons.add('Beginner friendly');
      }

      if (trainingPreference == 1 && specs.trainability <= 2) {
        finalScore += 5.0;
        reasons.add('Matches your training style');
      }

      if (specs.hypoallergenic) {
        reasons.add('Hypoallergenic');
      }

      finalScore = finalScore.clamp(10.0, 100.0);

      if (finalScore >= 50) {
        results.add(
          MatchResult(
            breed: breed,
            matchPercentage: finalScore.round(),
            matchReasons: reasons.take(3).toList(),
            warnings: warnings.take(2).toList(),
          ),
        );
      }
    }

    results.sort((a, b) => b.matchPercentage.compareTo(a.matchPercentage));
    return results.take(20).toList();
  }
}
