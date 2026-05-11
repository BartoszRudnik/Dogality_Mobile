import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/core/services/nonce_service.dart';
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
    required NonceService nonceService,
  }) : _nonceService = nonceService,
       _firebaseAuth = firebaseAuth,
       _firestore = firestore,
       _purchaseService = purchaseService;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final PurchaseService _purchaseService;
  final NonceService _nonceService;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  @override
  Stream<UserEntity> get user {
    return _firebaseAuth.authStateChanges().switchMap((firebaseUser) {
      if (firebaseUser == null) {
        return Stream.value(UserEntity.empty);
      }

      return _firestore.collection('users').doc(firebaseUser.uid).snapshots().map((snapshot) {
        if (!snapshot.exists) {
          return UserModel(
            id: firebaseUser.uid,
            isAnonymous: firebaseUser.uid.contains('RCAnonymousID'),
          );
        }
        return UserModel.fromFirestore(snapshot, firebaseUser);
      });
    });
  }

  @override
  Future<void> signInWithRevenueCat() async {
    final rcUserId = await _purchaseService.getAppUserId();
    final currentUser = _firebaseAuth.currentUser;

    if (currentUser != null && currentUser.uid == rcUserId) return;

    final result = await _functions.httpsCallable('loginWithRevenueCat').call<Map<String, dynamic>>({
      'rcUserId': rcUserId,
    });

    final token = result.data['token'] as String;
    await _firebaseAuth.signInWithCustomToken(token);
  }

  @override
  Future<void> signInWithApple() async {
    final rawNonce = _nonceService.generateNonce();
    final nonce = _nonceService.sha256ofString(rawNonce);

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
    );

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      accessToken: appleCredential.authorizationCode,
      rawNonce: rawNonce,
    );

    final oldRcUserId = await _purchaseService.getAppUserId();

    UserCredential userCredential;

    try {
      userCredential = await _firebaseAuth.signInWithCredential(oauthCredential);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use' || e.code == 'email-already-in-use') {
        userCredential = await _firebaseAuth.signInWithCredential(
          e.credential ?? oauthCredential,
        );
      } else {
        rethrow;
      }
    }

    final user = userCredential.user;
    if (user == null) return;

    await _purchaseService.logIn(user.uid);

    await _migrateAndCleanup(fromUid: oldRcUserId, toUid: user.uid);

    await signInWithRevenueCat();

    await _upsertAppleUserProfile(user, appleCredential);

    await _recoverCredits(user.uid);
  }

  @override
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final oldRcUserId = await _purchaseService.getAppUserId();

    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) return;

    await _purchaseService.logIn(user.uid);
    await _migrateAndCleanup(fromUid: oldRcUserId, toUid: user.uid);
    await signInWithRevenueCat();
    await _recoverCredits(user.uid);
  }

  @override
  Future<void> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final oldRcUserId = await _purchaseService.getAppUserId();

    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).set({
      'email': email,
      'created_at': FieldValue.serverTimestamp(),
      'wallet': {
        'report_credits': 0,
        'has_unlimited_comparisons': false,
      },
    });

    await _purchaseService.logIn(user.uid);
    await _migrateAndCleanup(fromUid: oldRcUserId, toUid: user.uid);
    await signInWithRevenueCat();
    await _recoverCredits(user.uid);
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _purchaseService.logOut();
    try {
      await signInWithRevenueCat();
    } on Exception catch (_) {}
  }

  @override
  Future<void> deleteAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return;

    await _reauthenticateWithApple(user);

    await _firestore.collection('users').doc(user.uid).delete();
    await _purchaseService.logOut();
    await user.delete();

    await signInWithRevenueCat();
  }

  Future<void> _migrateAndCleanup({
    required String fromUid,
    required String toUid,
  }) async {
    if (fromUid == toUid) return;

    try {
      final oldDoc = await _firestore.collection('users').doc(fromUid).get();

      if (!oldDoc.exists) return;

      final userData = oldDoc.data();
      final wallet = userData?['wallet'] as Map<String, dynamic>?;
      final oldCredits = wallet?['report_credits'] as int? ?? 0;

      await _firestore.runTransaction((tx) async {
        if (oldCredits > 0) {
          final newRef = _firestore.collection('users').doc(toUid);
          tx.set(
            newRef,
            {
              'wallet': {
                'report_credits': FieldValue.increment(oldCredits),
              },
            },
            SetOptions(merge: true),
          );
        }

        final oldRef = _firestore.collection('users').doc(fromUid);
        tx.delete(oldRef);
      });
    } on Exception catch (_) {}
  }

  Future<void> _reauthenticateWithApple(User user) async {
    final rawNonce = _nonceService.generateNonce();
    final nonce = _nonceService.sha256ofString(rawNonce);

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [],
      nonce: nonce,
    );

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      rawNonce: rawNonce,
      accessToken: appleCredential.authorizationCode,
    );

    await user.reauthenticateWithCredential(oauthCredential);
  }

  Future<void> _upsertAppleUserProfile(
    User user,
    AuthorizationCredentialAppleID appleCredential,
  ) async {
    final givenName = appleCredential.givenName;
    final familyName = appleCredential.familyName;
    final email = appleCredential.email ?? user.email;
    final displayName = [givenName, familyName].where((s) => s != null && s.isNotEmpty).join(' ');

    if (displayName.isNotEmpty) {
      await user.updateDisplayName(displayName);
    }

    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'email': email,
        'display_name': displayName.isNotEmpty ? displayName : null,
        'created_at': FieldValue.serverTimestamp(),
        'wallet': {
          'report_credits': 0,
          'has_unlimited_comparisons': false,
        },
      });
    } else {
      await docRef.set(
        {
          if (displayName.isNotEmpty) 'display_name': displayName,
          'email': ?email,
        },
        SetOptions(merge: true),
      );
    }
  }

  Future<void> _recoverCredits(String uid) async {
    try {
      final customerInfo = await _purchaseService.getCustomerInfo();
      final originalAppUserId = customerInfo.originalAppUserId;

      final purchasesDoc = await _firestore.collection('purchases').doc(originalAppUserId).get();

      if (!purchasesDoc.exists) return;

      final data = purchasesDoc.data()!;
      final totalBought = data['total_credits_purchased'] as int? ?? 0;
      final totalUsed = data['total_credits_used'] as int? ?? 0;
      final creditsToRecover = (totalBought - totalUsed).clamp(0, 9999);

      if (creditsToRecover <= 0) return;

      final userDoc = await _firestore.collection('users').doc(uid).get();
      final userData = userDoc.data();
      final currentCredits = (userData?['wallet'] as Map<String, dynamic>?)?['report_credits'] as int? ?? 0;

      if (creditsToRecover <= currentCredits) return;

      await _firestore.collection('users').doc(uid).set(
        {
          'wallet': {'report_credits': creditsToRecover},
        },
        SetOptions(merge: true),
      );
    } on Exception catch (_) {}
  }
}
