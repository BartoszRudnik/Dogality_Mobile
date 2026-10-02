import 'package:dogality/features/results/domain/entities/match_result.dart';

enum ReportSampleFocus { activity, grooming, noise, general }

ReportSampleFocus reportSampleFocus(
  MatchResult match,
  Map<String, Object> userAnswers,
) {
  final warnings = match.warnings;
  final activityAnswer = userAnswers['activity_level'];
  final activityLevel = activityAnswer is int ? activityAnswer : 3;
  if (warnings.any(
        (warning) =>
            warning == 'High grooming needs' ||
            warning == 'Higher grooming costs',
      ) ||
      (match.breed.specs.groomingNeeds >= 4 && userAnswers['grooming'] == 1)) {
    return ReportSampleFocus.grooming;
  }
  if (warnings.any(
        (warning) =>
            warning == 'Activity level mismatch' ||
            warning == 'Needs a lot of daily exercise',
      ) ||
      (match.breed.specs.energyLevel >= 4 && activityLevel <= 3)) {
    return ReportSampleFocus.activity;
  }
  if (warnings.contains('Can be vocal') ||
      (match.breed.specs.barkingLevel >= 4 && userAnswers['barking'] == 1)) {
    return ReportSampleFocus.noise;
  }
  return ReportSampleFocus.general;
}
