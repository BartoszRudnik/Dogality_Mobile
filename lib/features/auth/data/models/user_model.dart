import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/auth/domain/entities/user_entity.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    super.email,
    super.isAnonymous,
    super.reportCredits,
    super.hasUnlimitedComparisons,
  });

  factory UserModel.fromFirebaseAuth(firebase_auth.User firebaseUser) {
    return UserModel(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      isAnonymous: firebaseUser.isAnonymous,
    );
  }

  factory UserModel.fromFirestore(
    DocumentSnapshot doc,
    firebase_auth.User firebaseUser,
  ) {
    final data = doc.data() as Map<String, dynamic>?;
    final wallet = data?['wallet'] as Map<String, dynamic>?;

    return UserModel(
      id: doc.id,
      email: firebaseUser.email ?? '',
      isAnonymous: firebaseUser.isAnonymous,
      // Parsowanie portfela
      reportCredits: (wallet?['report_credits'] as num?)?.toInt() ?? 0,
      hasUnlimitedComparisons:
          wallet?['has_unlimited_comparisons'] as bool? ?? false,
    );
  }
}
