import 'dart:async';

import 'package:dogality/features/auth/domain/entities/user_entity.dart';
import 'package:dogality/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthState.unknown()) {
    _userSubscription = _authRepository.user.listen(
      (user) {
        if (user.isNotEmpty) {
          emit(AuthState.authenticated(user));
        } else {
          emit(const AuthState.unauthenticated());
        }
      },
    );
  }

  final AuthRepository _authRepository;
  StreamSubscription<UserEntity>? _userSubscription;

  Future<void> logOut() async {
    try {
      await _authRepository.signOut();
    } on Exception catch (_) {}
  }

  Future<void> deleteAccount() async {
    try {
      await _authRepository.deleteAccount();
    } on Exception catch (_) {}
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel().ignore();
    return super.close();
  }
}
