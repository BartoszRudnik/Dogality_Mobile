import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';

class FamilyReportPersonalization {
  const FamilyReportPersonalization._();

  static BreedReportPersonalization fromFamilyResult({
    required FamilyQuizSession session,
    required FamilyQuizResult result,
    required FamilyQuizBreedMatch match,
  }) {
    final reasons = <String>[
      '${result.participantCount} family members considered',
      ...match.strengths.take(3),
    ];
    final warnings = <String>[
      ...match.warnings.take(2),
      ...result.conflicts.map((conflict) => conflict.description).take(3),
    ];

    return BreedReportPersonalization(
      userAnswers: const {},
      matchPercentage: match.matchPercentage,
      matchReasons: reasons,
      warnings: warnings,
      decisionContext: BreedReportDecisionContext.family,
      participantCount: result.participantCount,
      familySessionId: session.id,
    );
  }
}
