import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/history/domain/entities/unlocked_comparison_item.dart';
import 'package:dogality/features/history/domain/entities/unlocked_report_item.dart';
import 'package:dogality/features/history/domain/repositories/reports_history_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportsHistoryRepositoryImpl implements ReportsHistoryRepository {
  ReportsHistoryRepositoryImpl({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  @override
  Future<List<UnlockedReportItem>> getUnlockedBreedReports() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('unlocked_reports')
        .orderBy('unlockedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return UnlockedReportItem(
        id: doc.id,
        breedId: data['breedId'] as String? ?? doc.id,
        breedName: data['breedName'] as String? ?? 'Unknown Breed',
        unlockedAt:
            (data['unlockedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        markdownContent: data['markdown'] as String?,
      );
    }).toList();
  }

  @override
  Future<List<UnlockedComparisonItem>> getUnlockedComparisons() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('unlocked_comparisons')
        .orderBy('unlockedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return UnlockedComparisonItem(
        id: doc.id,
        breed1: data['breed1'] as String? ?? 'Unknown',
        breed2: data['breed2'] as String? ?? 'Unknown',
        breed1Id: data['breed1Id'] as String?,
        breed2Id: data['breed2Id'] as String?,
        unlockedAt:
            (data['unlockedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
    }).toList();
  }
}
