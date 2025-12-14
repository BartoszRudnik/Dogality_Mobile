import 'package:dogality/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Stream<UserEntity> get user;
  Future<void> signInAnonymously();
  Future<void> signInWithApple();
  Future<void> signInWithEmailAndPassword(String email, String password);
  Future<void> signUpWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<void> deleteAccount();
}
