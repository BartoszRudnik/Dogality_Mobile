import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';

class MatchingEngine {
  List<MatchResult> findMatches(
    List<Breed> breeds,
    Map<String, Object> answers,
  ) {
    List<MatchResult> results = [];

    final livingSpace = answers['living_space'] as int? ?? 3;
    final activityLevel = answers['activity_level'] as int? ?? 3;
    final experience = answers['experience'] as int? ?? 3;
    final timeCommitment = answers['time_commitment'] as int? ?? 3;
    final hasKids = answers['kids'] as bool? ?? false;
    final climate = answers['climate'] as int? ?? 3;
    final noiseTolerance = answers['barking'] as int? ?? 3;
    final groomingTime = answers['grooming'] as int? ?? 3;

    for (var breed in breeds) {
      final specs = breed.specs;
      List<String> reasons = [];
      List<String> warnings = [];
      bool isDisqualified = false;

      if (livingSpace == 1 && specs.size >= 4) isDisqualified = true;
      if (hasKids && specs.kidsFriendly < 3) isDisqualified = true;
      if (experience == 1 && specs.trainability < 2) isDisqualified = true;

      if (isDisqualified) continue;

      double penalty = 0.0;

      int energyDiff = (activityLevel - specs.energyLevel).abs();
      penalty += energyDiff * 3.0;
      if (energyDiff == 0) reasons.add("Perfect energy match");
      if (energyDiff >= 2) warnings.add("Activity level mismatch");

      if (livingSpace < 3 && specs.energyLevel > 4) {
        penalty += 10.0;
        warnings.add("Needs more space");
      }

      if (timeCommitment == 5 && specs.independenceLevel < 3) {
        penalty += 15.0;
        warnings.add("Separation anxiety risk");
      } else if (timeCommitment == 5 && specs.independenceLevel >= 4) {
        reasons.add("Independent nature");
      }

      if (climate == 1 && specs.heatTolerance < 3) {
        penalty += (3 - specs.heatTolerance) * 5.0;
        warnings.add("Heat sensitive");
      }
      if (climate == 5 && specs.coldTolerance < 3) {
        penalty += (3 - specs.coldTolerance) * 5.0;
        warnings.add("Cold sensitive");
      }

      if (noiseTolerance == 1 && specs.barkingLevel > 3) {
        penalty += (specs.barkingLevel - 2) * 4.0;
        warnings.add("Can be vocal");
      }
      if (groomingTime == 1 && specs.groomingNeeds > 3) {
        penalty += (specs.groomingNeeds - 2) * 3.0;
      }

      double finalScore = 100.0 - penalty;

      if (experience == 1 && specs.trainability >= 4) {
        finalScore += 5.0;
        reasons.add("Beginner friendly");
      }

      finalScore = finalScore.clamp(10.0, 100.0);

      if (finalScore >= 60) {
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

    return results;
  }
}
