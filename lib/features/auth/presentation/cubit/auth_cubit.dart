import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/auth/domain/use_cases/auth_use_cases.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LoginWithGoogleUseCase _loginWithGoogleUseCase;
  final SignUpWithGoogleUseCase _signUpWithGoogleUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;
  final SignOutUseCase _signOutUseCase;

  AuthCubit(
    this._getCurrentUserUseCase,
    this._loginUseCase,
    this._registerUseCase,
    this._loginWithGoogleUseCase,
    this._signUpWithGoogleUseCase,
    this._resetPasswordUseCase,
    this._signOutUseCase,
  ) : super(const AuthState());

  Future<void> checkAuthSession() async {
    final result = await _getCurrentUserUseCase();
    switch (result) {
      case Success(:final data):
        if (data != null) {
          emit(state.copyWith(
            status: AuthStatus.authenticated,
            user: data,
          ));
        } else {
          emit(state.copyWith(
            status: AuthStatus.unauthenticated,
            clearUser: true,
          ));
        }
      case ErrorResult():
        emit(state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
        ));
    }
  }

  void setInitialUser(UserEntity? user) {
    if (user != null) {
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
      ));
    } else {
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
      ));
    }
  }

  void updateUser(UserEntity user) {
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: user,
    ));
  }

  void clearUser() {
    emit(state.copyWith(
      status: AuthStatus.unauthenticated,
      clearUser: true,
    ));
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _loginUseCase(email: email, password: password);
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: AuthStatus.authenticated,
          user: data,
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }

  Future<void> loginWithGoogle() async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _loginWithGoogleUseCase();
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: AuthStatus.authenticated,
          user: data,
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required String avatarName,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _registerUseCase(
      name: name,
      email: email,
      password: password,
      phoneNumber: phoneNumber,
      avatarName: avatarName,
    );
    switch (result) {
      case Success():
        emit(state.copyWith(
          status: AuthStatus.registered,
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }

  Future<void> signUpWithGoogle({required String phoneNumber}) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _signUpWithGoogleUseCase(phoneNumber: phoneNumber);
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: AuthStatus.authenticated,
          user: data,
          successMessage: 'Welcome ${data.name}',
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }

  Future<void> resetPassword({required String email}) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _resetPasswordUseCase(email: email);
    switch (result) {
      case Success():
        emit(state.copyWith(
          status: AuthStatus.passwordResetSent,
          successMessage: 'Email sent successfully',
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }

  Future<void> signOut() async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _signOutUseCase();
    switch (result) {
      case Success():
        emit(state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }
}
