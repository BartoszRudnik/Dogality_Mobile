import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/explore/data/datasources/comparison_data_source.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ComparisonRemoteDataSource implements ComparisonDataSource {
  ComparisonRemoteDataSource({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseFunctions? functions,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<Map<String, dynamic>> compareBreeds(
    String breed1,
    String breed2,
  ) async {
    try {
      final callable = _functions.httpsCallable('compareBreeds');

      final result = await callable.call<Map<String, dynamic>>({
        'breed1': breed1,
        'breed2': breed2,
      });

      return Map<String, dynamic>.from(result.data);
    } catch (e) {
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
      final docSnap = await _firestore
          .collection('breed_comparisons')
          .doc(docId)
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
