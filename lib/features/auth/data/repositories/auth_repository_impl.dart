import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/core/services/purchase_service.dart';
import 'package:dogality/features/auth/data/models/user_model.dart';
import 'package:dogality/features/auth/domain/entities/user_entity.dart';
import 'package:dogality/features/auth/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    required PurchaseService purchaseService,
  }) : _firebaseAuth = firebaseAuth,
       _firestore = firestore,
       _purchaseService = purchaseService;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final PurchaseService _purchaseService;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  @override
  Stream<UserEntity> get user {
    return _firebaseAuth.authStateChanges().switchMap((firebaseUser) {
      if (firebaseUser == null) {
        return Stream.value(UserEntity.empty);
      }

      return _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .snapshots()
          .map((snapshot) {
            if (!snapshot.exists) {
              return UserModel(
                id: firebaseUser.uid,
                isAnonymous: firebaseUser.isAnonymous,
                reportCredits: 0,
                hasUnlimitedComparisons: false,
              );
            }
            return UserModel.fromFirestore(snapshot);
          });
    });
  }

  @override
  Future<void> signInAnonymously() async {
    try {
      if (_firebaseAuth.currentUser != null) {
        return;
      }

      final rcUserId = await _purchaseService.getAppUserId();

      final result = await _functions
          .httpsCallable('loginWithRevenueCat')
          .call<Map<String, dynamic>>({'rcUserId': rcUserId});

      final token = result.data['token'] as String;

      await _firebaseAuth.signInWithCustomToken(token);
    } catch (_) {
      rethrow;
    }
  }
}
