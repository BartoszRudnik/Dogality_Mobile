import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.isAnonymous,
    required super.reportCredits,
    required super.hasUnlimitedComparisons,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    final wallet = data?['wallet'] as Map<String, dynamic>?;

    return UserModel(
      id: doc.id,
      isAnonymous: (data?['is_anonymous'] as bool?) ?? true,
      reportCredits: (wallet?['report_credits'] as num?)?.toInt() ?? 0,
      hasUnlimitedComparisons:
          wallet?['has_unlimited_comparisons'] as bool? ?? false,
    );
  }
}
