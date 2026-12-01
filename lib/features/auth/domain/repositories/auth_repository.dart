import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Result<UserEntity?>> getCurrentUser();

  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Result<UserEntity>> register({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required String avatarName,
  });

  Future<Result<UserEntity>> loginWithGoogle();

  Future<Result<UserEntity>> signUpWithGoogle({
    required String phoneNumber,
  });

  Future<Result<void>> resetPassword({required String email});

  Future<Result<void>> signOut();
}
