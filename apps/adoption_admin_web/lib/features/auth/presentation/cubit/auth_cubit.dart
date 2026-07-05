import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState());

  Future<void> checkAuth() async {
    emit(state.copyWith(status: AuthStatus.unauthenticated));
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));

    await Future<void>.delayed(const Duration(milliseconds: 500));

    emit(
      state.copyWith(
        status: AuthStatus.authenticated,
        userId: 'demo-user-id',
        email: email,
      ),
    );
  }

  Future<void> signOut() async {
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
