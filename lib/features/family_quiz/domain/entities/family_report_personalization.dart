import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';

class FamilyReportPersonalization {
  const FamilyReportPersonalization._();

  static const _booleanKeys = {'kids', 'hypoallergenic'};
  static const _restrictiveKeys = {'living_space', 'budget'};
  static const _supportedKeys = {
    'living_space',
    'dog_size',
    'activity_level',
    'experience',
    'time_commitment',
    'trainability_preference',
    'climate',
    'barking',
    'grooming',
    'budget',
    'dog_role',
    'kids',
    'hypoallergenic',
  };

  static BreedReportPersonalization fromFamilyResult({
    required FamilyQuizSession session,
    required FamilyQuizResult result,
    required FamilyQuizBreedMatch match,
  }) {
    final answers = _aggregateAnswers(
      session.participants.map((participant) => participant.answers),
    );
    final reasons = <String>[
      '${result.participantCount} family members considered',
      ...match.strengths.take(3),
    ];
    final warnings = <String>[
      ...match.warnings.take(2),
      ...result.conflicts.map((conflict) => conflict.description).take(3),
    ];

    return BreedReportPersonalization(
      userAnswers: answers,
      matchPercentage: match.matchPercentage,
      matchReasons: reasons,
      warnings: warnings,
      decisionContext: BreedReportDecisionContext.family,
      participantCount: result.participantCount,
    );
  }

  static Map<String, Object> _aggregateAnswers(
    Iterable<Map<String, dynamic>> answersList,
  ) {
    final result = <String, Object>{};
    final answers = answersList.where((answers) => answers.isNotEmpty).toList();

    for (final key in _supportedKeys) {
      final values = answers
          .map((participantAnswers) => participantAnswers[key])
          .where((value) => value is bool || value is num)
          .toList();
      if (values.isEmpty) continue;

      if (_booleanKeys.contains(key)) {
        result[key] = values.any((value) => value == true);
        continue;
      }

      final numericValues = values
          .whereType<num>()
          .map((value) => value.toDouble())
          .toList();
      if (numericValues.isEmpty) continue;

      final aggregate = _restrictiveKeys.contains(key)
          ? numericValues.reduce((left, right) => left < right ? left : right)
          : numericValues.reduce((left, right) => left + right) /
                numericValues.length;

      result[key] = _nearestSupportedAnswer(aggregate);
    }

    return result;
  }

  static int _nearestSupportedAnswer(double value) {
    const answers = [1, 3, 5];
    return answers.reduce(
      (closest, candidate) =>
          (candidate - value).abs() < (closest - value).abs()
          ? candidate
          : closest,
    );
  }
}
