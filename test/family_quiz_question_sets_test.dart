import 'package:dogality/features/family_quiz/presentation/constants/family_quiz_question_sets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('host answers shared home facts once before personal preferences', () {
    final hostQuestions = familyQuizQuestionIdsForHost(isHost: true);

    expect(hostQuestions, hasLength(13));
    expect(
      hostQuestions.take(familyQuizHouseholdQuestionIds.length),
      orderedEquals(familyQuizHouseholdQuestionIds),
    );
  });

  test('participants answer only personal preferences', () {
    final participantQuestions = familyQuizQuestionIdsForHost(isHost: false);

    expect(
      participantQuestions,
      orderedEquals(familyQuizPreferenceQuestionIds),
    );
    expect(
      participantQuestions.toSet().intersection(
        familyQuizHouseholdQuestionIds.toSet(),
      ),
      isEmpty,
    );
  });
}
