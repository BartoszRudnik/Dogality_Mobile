import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

const _explanationCodes = <String, String>{
  'Perfect energy match': 'perfectEnergy',
  'Activity level mismatch': 'activityMismatch',
  'Needs a lot of daily exercise': 'needsDailyExercise',
  'Ideal size': 'idealSize',
  'Different size than preferred': 'differentSize',
  'Large breed for apartment living': 'largeApartment',
  'Needs more room than average': 'needsRoom',
  'Very challenging for first-time owners': 'firstTimeChallenge',
  'May be harder for a beginner': 'beginnerChallenge',
  'Beginner friendly': 'beginnerFriendly',
  'Highly trainable': 'highlyTrainable',
  'Harder to train': 'harderToTrain',
  'Matches your training style': 'trainingStyle',
  'Separation anxiety risk': 'separationRisk',
  'Independent nature': 'independentNature',
  'Enjoys close companionship': 'closeCompanionship',
  'Good with children': 'goodWithChildren',
  'Sensitive to heat': 'heatSensitive',
  'Handles warm weather well': 'warmWeather',
  'Sensitive to cold': 'coldSensitive',
  'Handles cold weather well': 'coldWeather',
  'Can be vocal': 'vocal',
  'Quiet breed': 'quietBreed',
  'High grooming needs': 'highGrooming',
  'Low grooming needs': 'lowGrooming',
  'Good guardian': 'goodGuardian',
  'Less protective than expected': 'lessProtective',
  'Strong guarding instincts': 'guardingInstincts',
  'Companion-oriented temperament': 'companionTemperament',
  'Higher food costs': 'higherFoodCosts',
  'Higher grooming costs': 'higherGroomingCosts',
  'Hypoallergenic': 'hypoallergenic',
};

String localizeMatchExplanation(BuildContext context, String source) {
  final familyExplanation = switch (source) {
    'Training style aligns well' => context.l10n.familyReasonTrainingStyle,
    'Barking tolerance mismatch' => context.l10n.familyWarningBarkingTolerance,
    'Grooming needs may feel high' => context.l10n.familyWarningGrooming,
    'Strong fit for preferred dog role' => context.l10n.familyReasonDogRole,
    'Grooming upkeep may stretch budget' =>
      context.l10n.familyWarningGroomingBudget,
    _ => null,
  };
  if (familyExplanation != null) return familyExplanation;
  final code = _explanationCodes[source];
  return code == null ? source : context.l10n.matchExplanation(code);
}
