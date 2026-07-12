import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._firebaseAuth) : super(const AuthState());

  final FirebaseAuth _firebaseAuth;

  Future<void> checkAuth() async {
    emit(state.copyWith(status: AuthStatus.loading));

    final user = _firebaseAuth.currentUser;
    if (user == null) {
      emit(state.copyWith(status: AuthStatus.unauthenticated));
      return;
    }

    emit(
      state.copyWith(
        status: AuthStatus.authenticated,
        userId: user.uid,
        email: user.email,
      ),
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      emit(state.copyWith(status: AuthStatus.loading));

      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: 'User not found after sign in.',
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          userId: user.uid,
          email: user.email,
        ),
      );
    } on FirebaseAuthException catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.message ?? 'Sign in failed.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: 'Unexpected sign in error.',
        ),
      );
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
