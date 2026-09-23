import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/explore/domain/repositories/comparison_repository.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockComparisonRepository extends Mock implements ComparisonRepository {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockReviewService extends Mock implements ReviewService {}

void main() {
  test(
    'availability errors show a retry state instead of an unlock CTA',
    () async {
      final repository = _MockComparisonRepository();
      when(
        () => repository.getUnlockedReport('Maltese', 'Shih Tzu'),
      ).thenThrow(Exception('network unavailable'));
      final cubit = ComparisonCubit(
        repository: repository,
        analyticsService: _MockAnalyticsService(),
        reviewService: _MockReviewService(),
      );

      await cubit.checkAvailability('Maltese', 'Shih Tzu');

      expect(cubit.state, isA<ComparisonFailure>());
      await cubit.close();
    },
  );
}
