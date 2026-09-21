import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/explore/data/datasources/comparison_data_source.dart';
import 'package:dogality/features/explore/data/models/comparison_result_model.dart';
import 'package:dogality/features/explore/data/repositories/comparison_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeComparisonDataSource implements ComparisonDataSource {
  _FakeComparisonDataSource({this.unlockedComparison});

  final Map<String, dynamic>? unlockedComparison;
  int compareCalls = 0;

  @override
  Future<Map<String, dynamic>> compareBreeds(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  }) async {
    compareCalls++;
    return {
      'markdown': '# $breed1 vs $breed2',
      'source': 'gemini',
    };
  }

  @override
  Future<Map<String, dynamic>?> fetchUnlockedComparison(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  }) async => unlockedComparison;
}

void main() {
  test(
    'preserves the backend source for a newly generated comparison',
    () async {
      final dataSource = _FakeComparisonDataSource();
      final repository = ComparisonRepositoryImpl(remoteDataSource: dataSource);

      final result = await repository.getComparison('Maltese', 'Whippet');

      expect(result, isA<Success<ComparisonResultModel, Object>>());
      final comparison =
          (result as Success<ComparisonResultModel, Object>).value;
      expect(comparison.source, 'gemini');
      expect(comparison.markdownContent, '# Maltese vs Whippet');
      expect(dataSource.compareCalls, 1);
    },
  );

  test(
    'loads an unlocked comparison only through the protected endpoint',
    () async {
      final dataSource = _FakeComparisonDataSource(
        unlockedComparison: {
          'markdown': '# Cached comparison',
          'source': 'unlocked_cache',
        },
      );
      final repository = ComparisonRepositoryImpl(remoteDataSource: dataSource);

      final comparison = await repository.getUnlockedReport(
        'Maltese',
        'Whippet',
      );

      expect(comparison, isNotNull);
      expect(comparison!.source, 'unlocked_cache');
      expect(comparison.markdownContent, '# Cached comparison');
      expect(dataSource.compareCalls, 0);
    },
  );
}
