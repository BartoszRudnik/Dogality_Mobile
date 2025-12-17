import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  @override
  Future<bool> hasAccessToAiFeature() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();

      if (!doc.exists) return false;

      final data = doc.data();
      final walletData = data?['wallet'] as Map<String, dynamic>?;

      if (walletData == null) return false;

      final hasUnlimited = walletData['has_unlimited_comparisons'] == true;
      final credits = walletData['report_credits'] as int? ?? 0;

      return hasUnlimited || credits > 0;
    } on Exception catch (_) {
      return false;
    }
  }
}
