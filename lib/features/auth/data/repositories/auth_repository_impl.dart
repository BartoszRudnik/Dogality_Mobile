import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/core/services/purchase_service.dart';
import 'package:dogality/features/auth/data/models/user_model.dart';
import 'package:dogality/features/auth/domain/entities/user_entity.dart';
import 'package:dogality/features/auth/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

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
              );
            }
            return UserModel.fromFirestore(snapshot, firebaseUser);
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

  @override
  Future<void> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final credential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final currentUser = _firebaseAuth.currentUser;
      if (currentUser != null && currentUser.isAnonymous) {
        await currentUser.linkWithCredential(credential);
      } else {
        await _firebaseAuth.signInWithCredential(credential);
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        await _firestore.collection('users').doc(credential.user!.uid).set(
          {
            'email': email,
            'created_at': FieldValue.serverTimestamp(),
            'wallet': {
              'report_credits': 0,
              'has_unlimited_comparisons': false,
            },
          },
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteAccount() async {
    await _firebaseAuth.currentUser?.delete();
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
