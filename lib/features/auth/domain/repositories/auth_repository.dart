import 'package:dogality/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Stream<UserEntity> get user;
  Future<void> signInWithRevenueCat();
  Future<void> signInWithApple();
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  });
  Future<void> signUpWithEmailAndPassword({
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> deleteAccount();
}
