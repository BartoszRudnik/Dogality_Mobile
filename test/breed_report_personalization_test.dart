import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const reasons = ['Ideal size', 'Beginner friendly'];
  const warnings = ['Activity level mismatch'];

  BreedReportPersonalization profile({
    required Map<String, Object> answers,
    int matchPercentage = 92,
  }) {
    return BreedReportPersonalization(
      userAnswers: answers,
      matchPercentage: matchPercentage,
      matchReasons: reasons,
      warnings: warnings,
    );
  }

  test('uses the same cache key for equivalent quiz answers', () {
    final first = profile(
      answers: {'activity_level': 3, 'living_space': 1, 'kids': true},
    );
    final second = profile(
      answers: {'kids': true, 'living_space': 1, 'activity_level': 3},
    );

    expect(
      first.cacheKeyForBreed('maltese'),
      second.cacheKeyForBreed('maltese'),
    );
  });

  test('separates reports when the decision profile changes', () {
    final lowActivity = profile(
      answers: {'activity_level': 1, 'living_space': 1, 'kids': false},
    );
    final highActivity = profile(
      answers: {'activity_level': 5, 'living_space': 1, 'kids': false},
    );

    expect(
      lowActivity.cacheKeyForBreed('maltese'),
      isNot(highActivity.cacheKeyForBreed('maltese')),
    );
  });
}
