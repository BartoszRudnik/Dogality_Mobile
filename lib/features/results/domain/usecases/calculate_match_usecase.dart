import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';

class CalculateMatchUseCase {
  List<MatchResult> call({
    required List<Breed> allBreeds,
    required Map<String, Object> userAnswers,
  }) {
    List<MatchResult> results = [];

    final livingSpace = userAnswers['living_space'] as int? ?? 3;
    final activityLevel = userAnswers['activity_level'] as int? ?? 3;
    final experience = userAnswers['experience'] as int? ?? 3;
    final timeCommitment = userAnswers['time_commitment'] as int? ?? 3;
    final hasKids = userAnswers['kids'] as bool? ?? false;
    final climate = userAnswers['climate'] as int? ?? 3;
    final noiseTolerance = userAnswers['barking'] as int? ?? 3;
    final groomingTime = userAnswers['grooming'] as int? ?? 3;

    for (var breed in allBreeds) {
      final specs = breed.specs;
      List<String> reasons = [];
      List<String> warnings = [];
      bool isDisqualified = false;

      if (livingSpace == 1 && specs.size >= 4) isDisqualified = true;

      if (hasKids && specs.kidsFriendly < 3) isDisqualified = true;

      if (experience == 1 && specs.trainability < 2) isDisqualified = true;

      if (isDisqualified) continue;

      double penalty = 0.0;

      int energyDiff = (activityLevel - specs.energyLevel).abs().toInt();
      penalty += energyDiff * 3.0;
      if (energyDiff == 0) reasons.add("Perfect energy match");
      if (energyDiff >= 2) warnings.add("Activity level mismatch");

      if (livingSpace < 3 && specs.energyLevel > 4) {
        penalty += 10.0;
        warnings.add("Needs more space to run");
      }

      if (timeCommitment == 5 && specs.independenceLevel < 3) {
        penalty += 15.0;
        warnings.add("Prone to separation anxiety");
      } else if (timeCommitment == 5 && specs.independenceLevel >= 4) {
        reasons.add("Can handle being alone");
      }

      if (climate == 1 && specs.heatTolerance < 3) {
        penalty += (3 - specs.heatTolerance) * 5.0;
        warnings.add("Struggles in hot weather");
      }

      if (climate == 5 && specs.coldTolerance < 3) {
        penalty += (3 - specs.coldTolerance) * 5.0;
        warnings.add("Needs a coat in winter");
      }

      if (noiseTolerance == 1 && specs.barkingLevel > 3) {
        penalty += (specs.barkingLevel - 2) * 4.0;
        warnings.add("Might be too vocal for neighbors");
      }

      if (groomingTime == 1 && specs.groomingNeeds > 3) {
        penalty += (specs.groomingNeeds - 2) * 3.0;
      }

      double finalScore = 100.0 - penalty;

      if (experience == 1 && specs.trainability >= 4) {
        finalScore += 5.0;
        reasons.add("Easy to train");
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
