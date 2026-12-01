import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/data/data_sources/auth_remote_data_source.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/auth/domain/repositories/auth_repository.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  Failure _mapException(Object e) {
    if (e is FirebaseAuthException) {
      if (e.code == 'network-request-failed') {
        return const NetworkFailure();
      }
      return AuthFailure(e.message ?? e.code, code: e.code);
    }
    if (e is GoogleSignInException) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const AuthFailure('Google sign-in canceled', code: 'canceled');
      }
      return const AuthFailure('Google sign-in failed');
    }
    if (e is FirebaseException) {
      return ServerFailure(e.message ?? e.code, code: e.code);
    }
    return UnknownFailure(e.toString().replaceFirst('Exception: ', ''));
  }

  @override
  Future<Result<UserEntity?>> getCurrentUser() async {
    try {
      final user = await _remoteDataSource.getCurrentUser();
      return Success(user);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _remoteDataSource.login(
        email: email,
        password: password,
      );
      return Success(user);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<UserEntity>> register({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required String avatarName,
  }) async {
    try {
      final user = await _remoteDataSource.register(
        name: name,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
        avatarName: avatarName,
      );
      return Success(user);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<UserEntity>> loginWithGoogle() async {
    try {
      final user = await _remoteDataSource.loginWithGoogle();
      return Success(user);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<UserEntity>> signUpWithGoogle({
    required String phoneNumber,
  }) async {
    try {
      final user = await _remoteDataSource.signUpWithGoogle(
        phoneNumber: phoneNumber,
      );
      return Success(user);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<void>> resetPassword({required String email}) async {
    try {
      await _remoteDataSource.resetPassword(email: email);
      return const Success(null);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return const Success(null);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }
}
