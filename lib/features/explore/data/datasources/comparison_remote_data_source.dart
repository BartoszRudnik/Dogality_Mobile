import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/explore/data/datasources/comparison_data_source.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ComparisonRemoteDataSource implements ComparisonDataSource {
  ComparisonRemoteDataSource({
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
  Future<Map<String, dynamic>> compareBreeds(
    String breed1,
    String breed2,
  ) async {
    try {
      final result = await _functions
          .httpsCallable(
            'compareBreeds',
          )
          .call<Map<String, dynamic>>({
            'breed1': breed1,
            'breed2': breed2,
          });

      return Map<String, dynamic>.from(result.data);
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<bool> checkIfUnlocked(String docId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return false;

    try {
      final docSnap = await _firestore
          .collection('users')
          .doc(userId)
          .collection('unlocked_comparisons')
          .doc(docId)
          .get();

      return docSnap.exists;
    } on Exception catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>?> fetchGlobalComparison(String docId) async {
    try {
      final docSnap = await _firestore.collection('breed_comparisons').doc(docId).get();

      if (docSnap.exists) {
        return docSnap.data();
      }
      return null;
    } on Exception catch (_) {
      return null;
    }
  }
}
