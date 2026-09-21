import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_report/data/datasources/breed_report_datasource.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BreedReportRemoteDatasource implements BreedReportDatasource {
  BreedReportRemoteDatasource({
    required FirebaseFunctions functions,
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required String Function() contentLanguageCode,
    AnalyticsService? analyticsService,
  }) : _functions = functions,
       _firestore = firestore,
       _auth = auth,
       _contentLanguageCode = contentLanguageCode,
       _analyticsService = analyticsService;

  final FirebaseFunctions _functions;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final String Function() _contentLanguageCode;
  final AnalyticsService? _analyticsService;

  @override
  Future<Map<String, dynamic>> generateBreedReport({
    required String breedName,
    required String breedId,
    BreedReportPersonalization? personalization,
  }) async {
    try {
      final result = await _functions
          .httpsCallable(
            'generateBreedReport',
          )
          .call<Map<String, dynamic>>({
            'breedName': breedName,
            'breedId': breedId,
            'locale': _contentLanguageCode(),
            if (personalization != null)
              'profile': personalization.toRequestPayload(),
          });

      final response = Map<String, dynamic>.from(result.data);
      _trackLoadedReport(response, locale: _contentLanguageCode());
      return Map<String, dynamic>.from(
        response['report'] as Map<dynamic, dynamic>,
      );
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> fetchExistingBreedReport({
    required String breedId,
    BreedReportPersonalization? personalization,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return null;

      final unlockedSnap = await _firestore
          .collection('users')
          .doc(userId)
          .collection('unlocked_reports')
          .doc(breedId)
          .get();

      if (!unlockedSnap.exists) {
        return null;
      }

      final unlockedData = unlockedSnap.data();
      final locale = _contentLanguageCode();
      final markdownByLocale = unlockedData?['markdownByLocale'];
      if (markdownByLocale is Map &&
          markdownByLocale[locale] is String &&
          (markdownByLocale[locale] as String).trim().isNotEmpty) {
        _trackLoadedReport(
          const {'source': 'unlocked_cache'},
          locale: locale,
        );
        return {
          ...unlockedData!,
          'markdown': markdownByLocale[locale],
        };
      }
      if (locale == 'en' &&
          unlockedData?['markdown'] is String &&
          (unlockedData!['markdown'] as String).trim().isNotEmpty) {
        _trackLoadedReport(
          const {'source': 'legacy_english_cache'},
          locale: locale,
        );
        return unlockedData;
      }

      final result = await _functions
          .httpsCallable('getUnlockedBreedReport')
          .call<Map<String, dynamic>>({'breedId': breedId, 'locale': locale});
      final response = Map<String, dynamic>.from(result.data);
      _trackLoadedReport(response, locale: locale);
      return Map<String, dynamic>.from(
        response['report'] as Map<dynamic, dynamic>,
      );
    } on FirebaseFunctionsException catch (error) {
      _analyticsService
          ?.logReportTranslationFailed(
            contentType: 'breed_report',
            locale: _contentLanguageCode(),
            errorCode: error.code,
          )
          .ignore();
      if (error.code == 'permission-denied' || error.code == 'not-found') {
        return null;
      }
      rethrow;
    } on Exception catch (_) {
      return null;
    }
  }

  void _trackLoadedReport(
    Map<String, dynamic> response, {
    required String locale,
  }) {
    final source = response['source'] as String? ?? 'unknown';
    final sourceLocale = response['sourceLocale'] as String?;
    _analyticsService
        ?.logLocalizedContentLoaded(
          contentType: 'breed_report',
          locale: locale,
          source: source,
        )
        .ignore();
    if (source == 'translated') {
      _analyticsService
          ?.logReportTranslationStarted(
            contentType: 'breed_report',
            locale: locale,
            sourceLocale: sourceLocale,
          )
          .ignore();
      _analyticsService
          ?.logReportTranslationCompleted(
            contentType: 'breed_report',
            locale: locale,
            source: source,
            cacheHit: false,
          )
          .ignore();
    }
  }
}
