import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/breed_report/data/datasources/breed_report_datasource.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BreedReportRemoteDatasource implements BreedReportDatasource {
  BreedReportRemoteDatasource({
    required FirebaseFunctions functions,
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required String Function() contentLanguageCode,
  }) : _functions = functions,
       _firestore = firestore,
       _auth = auth,
       _contentLanguageCode = contentLanguageCode;

  final FirebaseFunctions _functions;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final String Function() _contentLanguageCode;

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

      return Map<String, dynamic>.from(
        result.data['report'] as Map<dynamic, dynamic>,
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
        return {
          ...unlockedData!,
          'markdown': markdownByLocale[locale],
        };
      }
      if (locale == 'en' &&
          unlockedData?['markdown'] is String &&
          (unlockedData!['markdown'] as String).trim().isNotEmpty) {
        return unlockedData;
      }

      final result = await _functions
          .httpsCallable('getUnlockedBreedReport')
          .call<Map<String, dynamic>>({
            'breedId': breedId,
            'locale': locale,
          });
      return Map<String, dynamic>.from(
        result.data['report'] as Map<dynamic, dynamic>,
      );
    } on FirebaseFunctionsException catch (error) {
      if (error.code == 'permission-denied' || error.code == 'not-found') {
        return null;
      }
      rethrow;
    } on Exception catch (_) {
      return null;
    }
  }
}
