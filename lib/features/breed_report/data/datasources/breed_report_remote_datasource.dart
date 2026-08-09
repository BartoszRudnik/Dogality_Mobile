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
  }) : _functions = functions,
       _firestore = firestore,
       _auth = auth;

  final FirebaseFunctions _functions;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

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

      final reportId = personalization?.cacheKeyForBreed(breedId) ?? breedId;
      final unlockedSnap = await _firestore
          .collection('users')
          .doc(userId)
          .collection('unlocked_reports')
          .doc(reportId)
          .get();

      if (!unlockedSnap.exists) {
        return null;
      }

      final unlockedData = unlockedSnap.data();
      if (unlockedData?['markdown'] is String) {
        return unlockedData;
      }

      if (personalization != null) return null;

      final globalSnap = await _firestore
          .collection('breed_reports')
          .doc(breedId)
          .get();

      if (globalSnap.exists) {
        return globalSnap.data();
      }

      return null;
    } on Exception catch (_) {
      return null;
    }
  }
}
