import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/explore/data/datasources/comparison_data_source.dart';

class ComparisonRemoteDataSource implements ComparisonDataSource {
  ComparisonRemoteDataSource({
    required FirebaseFunctions functions,
    required String Function() contentLanguageCode,
    AnalyticsService? analyticsService,
  }) : _functions = functions,
       _contentLanguageCode = contentLanguageCode,
       _analyticsService = analyticsService;

  final FirebaseFunctions _functions;
  final String Function() _contentLanguageCode;
  final AnalyticsService? _analyticsService;

  @override
  Future<Map<String, dynamic>> compareBreeds(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  }) async {
    try {
      final result = await _functions
          .httpsCallable(
            'compareBreeds',
          )
          .call<Map<String, dynamic>>({
            'breed1': breed1,
            'breed2': breed2,
            ...?(breed1Id == null ? null : {'breed1Id': breed1Id}),
            ...?(breed2Id == null ? null : {'breed2Id': breed2Id}),
            'locale': _contentLanguageCode(),
          });

      final response = Map<String, dynamic>.from(result.data);
      _trackLoadedComparison(response, locale: _contentLanguageCode());
      return response;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> fetchUnlockedComparison(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  }) async {
    try {
      final locale = _contentLanguageCode();
      final result = await _functions
          .httpsCallable('getUnlockedComparison')
          .call<Map<String, dynamic>>({
            'breed1': breed1,
            'breed2': breed2,
            ...?(breed1Id == null ? null : {'breed1Id': breed1Id}),
            ...?(breed2Id == null ? null : {'breed2Id': breed2Id}),
            'locale': locale,
          });
      final response = Map<String, dynamic>.from(result.data);
      _trackLoadedComparison(response, locale: locale);
      return response;
    } on FirebaseFunctionsException catch (error) {
      _analyticsService
          ?.logReportTranslationFailed(
            contentType: 'breed_comparison',
            locale: _contentLanguageCode(),
            errorCode: error.code,
          )
          .ignore();
      if (error.code == 'permission-denied' ||
          error.code == 'not-found' ||
          error.code == 'unauthenticated') {
        return null;
      }
      rethrow;
    } on Exception catch (_) {
      return null;
    }
  }

  void _trackLoadedComparison(
    Map<String, dynamic> response, {
    required String locale,
  }) {
    final source = response['source'] as String? ?? 'unknown';
    final sourceLocale = response['sourceLocale'] as String?;
    _analyticsService
        ?.logLocalizedContentLoaded(
          contentType: 'breed_comparison',
          locale: locale,
          source: source,
        )
        .ignore();
    if (source == 'translated') {
      _analyticsService
          ?.logReportTranslationStarted(
            contentType: 'breed_comparison',
            locale: locale,
            sourceLocale: sourceLocale,
          )
          .ignore();
      _analyticsService
          ?.logReportTranslationCompleted(
            contentType: 'breed_comparison',
            locale: locale,
            source: source,
            cacheHit: false,
          )
          .ignore();
    }
  }
}
