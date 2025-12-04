import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/core/services/purchase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({required this.purchaseService});

  final PurchaseService purchaseService;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<void> signInAnonymously() async {
    try {
      if (_auth.currentUser != null) {
        return;
      }

      final rcUserId = await purchaseService.getAppUserId();

      final result = await _functions
          .httpsCallable('loginWithRevenueCat')
          .call<Map<String, dynamic>>({'rcUserId': rcUserId});

      final token = result.data['token'] as String;

      await _auth.signInWithCustomToken(token);
    } catch (_) {
      rethrow;
    }
  }

  String? get userId => _auth.currentUser?.uid;
}
