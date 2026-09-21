import 'package:dogality/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const LoginState.initial());

  final AuthRepository _authRepository;

  Future<void> logInAnonymously() async {
    if (state.status == LoginStatus.submitting) return;

    emit(state.copyWith(status: LoginStatus.submitting));
    try {
      await _authRepository.signInWithRevenueCat();
      emit(state.copyWith(status: LoginStatus.success));
    } on Exception catch (e) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: _mapErrorToCode(e),
        ),
      );
    }
  }

  Future<void> logInWithApple() async {
    if (state.status == LoginStatus.submitting) return;

    emit(state.copyWith(status: LoginStatus.submitting));
    try {
      await _authRepository.signInWithApple();
      emit(state.copyWith(status: LoginStatus.success));
    } on Exception catch (e) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: _mapErrorToCode(e),
        ),
      );
    }
  }

  Future<void> logInWithCredentials({
    required String email,
    required String password,
  }) async {
    if (state.status == LoginStatus.submitting) return;

    emit(state.copyWith(status: LoginStatus.submitting));
    try {
      await _authRepository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      emit(state.copyWith(status: LoginStatus.success));
    } on Exception catch (e) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: _mapErrorToCode(e),
        ),
      );
    }
  }

  Future<void> signUpWithCredentials({
    required String email,
    required String password,
  }) async {
    if (state.status == LoginStatus.submitting) return;

    emit(state.copyWith(status: LoginStatus.submitting));
    try {
      await _authRepository.signUpWithEmailAndPassword(
        email: email,
        password: password,
      );
      emit(state.copyWith(status: LoginStatus.success));
    } on Exception catch (e) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: _mapErrorToCode(e),
        ),
      );
    }
  }

  void clearError() {
    emit(state.copyWith(status: LoginStatus.initial));
  }

  String _mapErrorToCode(Object error) {
    final e = error.toString().toLowerCase();

    if (e.contains('user-not-found')) return 'userNotFound';
    if (e.contains('wrong-password')) return 'wrongPassword';
    if (e.contains('email-already-in-use')) return 'emailInUse';
    if (e.contains('invalid-email')) return 'invalidEmail';
    if (e.contains('sign_in_failed')) return 'signInCancelled';
    return 'generic';
  }
}
