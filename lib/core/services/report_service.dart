import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<Map<String, dynamic>> generateReport({
    required String breedName,
    required String breedId,
  }) async {
    try {
      final result = await _functions
          .httpsCallable('generateBreedReport')
          .call<Map<String, dynamic>>({
            'breedName': breedName,
            'breedId': breedId,
          });

      return Map<String, dynamic>.from(
        result.data['report'] as Map<String, dynamic>,
      );
    } catch (_) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> fetchExistingReport(String breedId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return null;

      final docSnap = await _firestore
          .collection('users')
          .doc(userId)
          .collection('reports')
          .doc(breedId)
          .get();

      if (docSnap.exists) {
        return docSnap.data();
      }

      return null;
    } on Exception catch (_) {
      return null;
    }
  }
}
