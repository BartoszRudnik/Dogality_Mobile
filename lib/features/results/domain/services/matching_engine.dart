import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';

class MatchingEngine {
  static const int scoringVersion = 2;
  static const double _minScore = 10;
  static const double _maxScore = 100;
  static const double _nonPerfectCap = 95;
  static const int _maxResults = 20;
  static const double _softMatchThreshold = 40;

  bool _asBool(Object? v) => v == true || v == 1;

  int _asInt(Object? v, int fallback) {
    if (v is int) return v;
    return fallback;
  }

  void _addReason(List<String> reasons, String value) {
    if (!reasons.contains(value)) reasons.add(value);
  }

  void _addWarning(List<String> warnings, String value) {
    if (!warnings.contains(value)) warnings.add(value);
  }

  _ScoredBreed? _scoreBreed(
    Breed breed,
    Map<String, Object> answers,
  ) {
    final specs = breed.specs;

    final livingSpace = _asInt(answers['living_space'], 3);
    final activityLevel = _asInt(answers['activity_level'], 3);
    final experience = _asInt(answers['experience'], 3);
    final timeCommitment = _asInt(answers['time_commitment'], 3);
    final hasKids = _asBool(answers['kids']);
    final climate = _asInt(answers['climate'], 3);
    final noiseTolerance = _asInt(answers['barking'], 3);
    final groomingTime = _asInt(answers['grooming'], 3);
    final trainingPreference = _asInt(answers['trainability_preference'], 5);
    final preferredSize = _asInt(answers['dog_size'], 3);
    final dogRole = _asInt(answers['dog_role'], 3);
    final budget = _asInt(answers['budget'], 3);
    final needsHypoallergenic = _asBool(answers['hypoallergenic']);

    final reasons = <String>[];
    final warnings = <String>[];

    var penalty = 0.0;
    var bonus = 0.0;
    var exactMatches = 0;
    var softMatches = 0;

    if (needsHypoallergenic && !specs.hypoallergenic) {
      return null;
    }

    if (hasKids && specs.kidsFriendly <= 2) {
      return null;
    }

    final energyDiff = (activityLevel - specs.energyLevel).abs();
    penalty += energyDiff * 3.0;
    if (energyDiff == 0) {
      exactMatches++;
      _addReason(reasons, 'Perfect energy match');
    } else if (energyDiff == 1) {
      softMatches++;
    } else if (energyDiff >= 2) {
      _addWarning(warnings, 'Activity level mismatch');
    }

    if (livingSpace == 1 && specs.energyLevel >= 5) {
      penalty += 12.0;
      _addWarning(warnings, 'Needs a lot of daily exercise');
    }

    final sizeDiff = (preferredSize - specs.size).abs();
    penalty += sizeDiff * 4.0;
    if (sizeDiff == 0) {
      exactMatches++;
      _addReason(reasons, 'Ideal size');
    } else if (sizeDiff == 1) {
      softMatches++;
    } else if (sizeDiff >= 2) {
      _addWarning(warnings, 'Different size than preferred');
    }

    if (livingSpace == 1 && specs.size >= 4) {
      penalty += 25.0;
      _addWarning(warnings, 'Large breed for apartment living');
    } else if (livingSpace <= 3 && specs.size == 5) {
      penalty += 10.0;
      _addWarning(warnings, 'Needs more room than average');
    } else {
      softMatches++;
    }

    if (experience == 1 && specs.trainability <= 1) {
      penalty += 20.0;
      _addWarning(warnings, 'Very challenging for first-time owners');
    } else if (experience == 1 && specs.trainability == 2) {
      penalty += 10.0;
      _addWarning(warnings, 'May be harder for a beginner');
    } else if (experience == 1 && specs.trainability >= 4) {
      bonus += 3.0;
      softMatches++;
      _addReason(reasons, 'Beginner friendly');
    }

    if (trainingPreference == 5) {
      if (specs.trainability >= 4) {
        bonus += 2.0;
        exactMatches++;
        _addReason(reasons, 'Highly trainable');
      } else if (specs.trainability < 3) {
        penalty += 10.0;
        _addWarning(warnings, 'Harder to train');
      }
    } else if (trainingPreference == 1 && specs.trainability <= 2) {
      bonus += 2.0;
      exactMatches++;
      _addReason(reasons, 'Matches your training style');
    } else {
      softMatches++;
    }

    if (timeCommitment == 5) {
      if (specs.independenceLevel < 3) {
        penalty += 20.0;
        _addWarning(warnings, 'Separation anxiety risk');
      } else if (specs.independenceLevel >= 4) {
        bonus += 2.0;
        exactMatches++;
        _addReason(reasons, 'Independent nature');
      } else {
        softMatches++;
      }
    } else if (timeCommitment == 1 && specs.independenceLevel <= 2) {
      bonus += 1.0;
      exactMatches++;
      _addReason(reasons, 'Enjoys close companionship');
    } else {
      softMatches++;
    }

    if (hasKids) {
      if (specs.kidsFriendly >= 4) {
        bonus += 2.0;
        exactMatches++;
        _addReason(reasons, 'Good with children');
      } else if (specs.kidsFriendly == 3) {
        softMatches++;
      }
    }

    if (climate == 1) {
      if (specs.heatTolerance < 3) {
        penalty += (3 - specs.heatTolerance) * 5.0;
        _addWarning(warnings, 'Sensitive to heat');
      } else if (specs.heatTolerance >= 4) {
        bonus += 1.0;
        exactMatches++;
        _addReason(reasons, 'Handles warm weather well');
      } else {
        softMatches++;
      }
    } else if (climate == 5) {
      if (specs.coldTolerance < 3) {
        penalty += (3 - specs.coldTolerance) * 5.0;
        _addWarning(warnings, 'Sensitive to cold');
      } else if (specs.coldTolerance >= 4) {
        bonus += 1.0;
        exactMatches++;
        _addReason(reasons, 'Handles cold weather well');
      } else {
        softMatches++;
      }
    } else {
      softMatches++;
    }

    if (noiseTolerance == 1) {
      if (specs.barkingLevel > 3) {
        penalty += (specs.barkingLevel - 2) * 4.0;
        _addWarning(warnings, 'Can be vocal');
      } else if (specs.barkingLevel <= 2) {
        bonus += 1.0;
        exactMatches++;
        _addReason(reasons, 'Quiet breed');
      } else {
        softMatches++;
      }
    }

    if (groomingTime == 1) {
      if (specs.groomingNeeds > 3) {
        penalty += (specs.groomingNeeds - 2) * 3.0;
        _addWarning(warnings, 'High grooming needs');
      } else if (specs.groomingNeeds <= 2) {
        bonus += 1.0;
        exactMatches++;
        _addReason(reasons, 'Low grooming needs');
      } else {
        softMatches++;
      }
    }

    if (dogRole == 5) {
      if (specs.protectiveness >= 4) {
        bonus += 2.0;
        exactMatches++;
        _addReason(reasons, 'Good guardian');
      } else if (specs.protectiveness < 3) {
        penalty += 10.0;
        _addWarning(warnings, 'Less protective than expected');
      } else {
        softMatches++;
      }
    } else if (dogRole == 1) {
      if (specs.protectiveness > 4) {
        penalty += 5.0;
        _addWarning(warnings, 'Strong guarding instincts');
      } else if (specs.protectiveness <= 2) {
        bonus += 1.0;
        exactMatches++;
        _addReason(reasons, 'Companion-oriented temperament');
      } else {
        softMatches++;
      }
    } else {
      softMatches++;
    }

    if (budget == 1) {
      if (specs.size >= 4) {
        penalty += 12.0;
        _addWarning(warnings, 'Higher food costs');
      } else {
        softMatches++;
      }

      if (specs.groomingNeeds >= 4) {
        penalty += 8.0;
        _addWarning(warnings, 'Higher grooming costs');
      } else {
        softMatches++;
      }
    } else {
      softMatches++;
    }

    if (specs.hypoallergenic) {
      _addReason(reasons, 'Hypoallergenic');
      if (needsHypoallergenic) {
        bonus += 1.0;
        exactMatches++;
      }
    }

    var finalScore = 100.0 - penalty + (bonus * 0.35);

    final perfectCoreMatch =
        energyDiff == 0 &&
        sizeDiff == 0 &&
        (!hasKids || specs.kidsFriendly >= 4) &&
        (!needsHypoallergenic || specs.hypoallergenic) &&
        !(livingSpace == 1 && specs.size >= 4) &&
        !(timeCommitment == 5 && specs.independenceLevel < 3) &&
        !(noiseTolerance == 1 && specs.barkingLevel > 3) &&
        !(groomingTime == 1 && specs.groomingNeeds > 3);

    if (!perfectCoreMatch || penalty > 0) {
      finalScore = finalScore.clamp(_minScore, _nonPerfectCap);
    } else {
      finalScore = finalScore.clamp(_minScore, _maxScore);
    }

    return _ScoredBreed(
      breed: breed,
      matchPercentage: finalScore.round(),
      matchReasons: reasons.take(3).toList(),
      warnings: warnings.take(2).toList(),
      exactMatches: exactMatches,
      softMatches: softMatches,
      penalty: penalty,
      perfectCoreMatch: perfectCoreMatch,
    );
  }

  List<MatchResult> findMatches(
    List<Breed> breeds,
    Map<String, Object> answers,
  ) {
    final scored = <_ScoredBreed>[];

    for (final breed in breeds) {
      final result = _scoreBreed(breed, answers);
      if (result != null) {
        scored.add(result);
      }
    }

    scored.sort((a, b) {
      final byPercentage = b.matchPercentage.compareTo(a.matchPercentage);
      if (byPercentage != 0) return byPercentage;

      final byPerfectCore = b.perfectCoreMatch.toString().compareTo(
        a.perfectCoreMatch.toString(),
      );
      if (byPerfectCore != 0) return byPerfectCore;

      final byExactMatches = b.exactMatches.compareTo(a.exactMatches);
      if (byExactMatches != 0) return byExactMatches;

      final bySoftMatches = b.softMatches.compareTo(a.softMatches);
      if (bySoftMatches != 0) return bySoftMatches;

      final byPenalty = a.penalty.compareTo(b.penalty);
      if (byPenalty != 0) return byPenalty;

      // Ranking must not change when localized breed names change.
      return a.breed.id.compareTo(b.breed.id);
    });

    final strongMatches = scored
        .where((r) => r.matchPercentage >= _softMatchThreshold)
        .take(_maxResults)
        .map((r) => r.toMatchResult())
        .toList();

    if (strongMatches.isNotEmpty) {
      return strongMatches;
    }

    return scored.take(_maxResults).map((r) => r.toMatchResult()).toList();
  }
}

class _ScoredBreed {
  const _ScoredBreed({
    required this.breed,
    required this.matchPercentage,
    required this.matchReasons,
    required this.warnings,
    required this.exactMatches,
    required this.softMatches,
    required this.penalty,
    required this.perfectCoreMatch,
  });
  final Breed breed;
  final int matchPercentage;
  final List<String> matchReasons;
  final List<String> warnings;
  final int exactMatches;
  final int softMatches;
  final double penalty;
  final bool perfectCoreMatch;

  MatchResult toMatchResult() {
    return MatchResult(
      breed: breed,
      matchPercentage: matchPercentage,
      matchReasons: matchReasons,
      warnings: warnings,
    );
  }
}
