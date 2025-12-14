import 'package:dogality/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Stream<UserEntity> get user;
  Future<void> signInAnonymously();
}
