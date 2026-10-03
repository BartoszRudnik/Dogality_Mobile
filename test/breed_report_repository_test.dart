import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/breed_report/data/datasources/breed_report_datasource.dart';
import 'package:dogality/features/breed_report/data/repositories/breed_report_availability_impl.dart';
import 'package:dogality/features/breed_report/data/repositories/breed_report_repository_impl.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBreedReportDatasource implements BreedReportDatasource {
  _FakeBreedReportDatasource({this.cachedReport, this.lookupError});

  final Map<String, dynamic>? cachedReport;
  final Exception? lookupError;
  int generationCalls = 0;

  @override
  Future<Map<String, dynamic>?> fetchExistingBreedReport({
    required String breedId,
    BreedReportPersonalization? personalization,
  }) async {
    if (lookupError case final error?) throw error;
    return cachedReport;
  }

  @override
  Future<Map<String, dynamic>> generateBreedReport({
    required String breedName,
    required String breedId,
    BreedReportPersonalization? personalization,
  }) async {
    generationCalls++;
    return {'markdown': 'Generated report for $breedName'};
  }
}

void main() {
  test(
    'reads an existing report without requesting a new generation',
    () async {
      final datasource = _FakeBreedReportDatasource(
        cachedReport: {'markdown': 'Cached report'},
      );
      final repository = BreedReportRepositoryImpl(
        breedReportDatasource: datasource,
      );

      final result = await repository.getCachedBreedReport('maltese');

      expect(result, isA<Success<BreedReport, Object>>());
      expect(
        (result as Success<BreedReport, Object>).value.markdownContent,
        'Cached report',
      );
      expect(datasource.generationCalls, 0);
      expect((result as Success<BreedReport, Object>).value.contentVersion, 1);
    },
  );

  test('reads a structured v2 report without losing its version', () async {
    final datasource = _FakeBreedReportDatasource(
      cachedReport: {
        'contentVersion': 2,
        'markdown': '## Why this may fit you',
        'sections': {
          'whyFits': ['A catalogue-backed reason'],
        },
      },
    );
    final repository = BreedReportRepositoryImpl(
      breedReportDatasource: datasource,
    );

    final result = await repository.getCachedBreedReport('maltese');
    expect(result, isA<Success<BreedReport, Object>>());
    final report = (result as Success<BreedReport, Object>).value;
    expect(report.contentVersion, 2);
    expect(report.markdownContent, '## Why this may fit you');
    expect(datasource.generationCalls, 0);
  });

  test(
    'reads v3 markdown without regenerating or losing its version',
    () async {
      final datasource = _FakeBreedReportDatasource(
        cachedReport: {
          'contentVersion': 3,
          'markdown': '## A realistic daily routine\nDetailed owned guidance.',
        },
      );
      final repository = BreedReportRepositoryImpl(
        breedReportDatasource: datasource,
      );
      final result = await repository.getCachedBreedReport('maltese');
      final report = (result as Success<BreedReport, Object>).value;
      expect(report.contentVersion, 3);
      expect(report.markdownContent, contains('Detailed owned guidance.'));
      expect(datasource.generationCalls, 0);
    },
  );

  test(
    'requests generation only through the explicit generation method',
    () async {
      final datasource = _FakeBreedReportDatasource(
        cachedReport: {'markdown': 'Cached report'},
      );
      final repository = BreedReportRepositoryImpl(
        breedReportDatasource: datasource,
      );

      final result = await repository.generateBreedReport('Maltese', 'maltese');

      expect(result, isA<Success<BreedReport, Object>>());
      expect(
        (result as Success<BreedReport, Object>).value.markdownContent,
        'Generated report for Maltese',
      );
      expect(datasource.generationCalls, 1);
    },
  );

  test(
    'availability distinguishes an absent report from a lookup failure',
    () async {
      final absent = BreedReportAvailabilityRepositoryImpl(
        breedReportRemoteDataSource: _FakeBreedReportDatasource(),
      );
      final failed = BreedReportAvailabilityRepositoryImpl(
        breedReportRemoteDataSource: _FakeBreedReportDatasource(
          lookupError: Exception('offline'),
        ),
      );

      final absentResult = await absent.checkBreedReportAvailability('maltese');
      final failedResult = await failed.checkBreedReportAvailability('maltese');

      expect((absentResult as Failure).error, isA<ReportNotFoundFailure>());
      expect((failedResult as Failure).error, isA<ServerFailure>());
    },
  );
}
