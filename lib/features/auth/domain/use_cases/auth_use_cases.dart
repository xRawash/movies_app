import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/auth/domain/repositories/auth_repository.dart';

@injectable
class GetCurrentUserUseCase {
  final AuthRepository _repository;

  GetCurrentUserUseCase(this._repository);

  Future<Result<UserEntity?>> call() => _repository.getCurrentUser();
}

@injectable
class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  Future<Result<UserEntity>> call({
    required String email,
    required String password,
  }) =>
      _repository.login(email: email, password: password);
}

@injectable
class RegisterUseCase {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  Future<Result<UserEntity>> call({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required String avatarName,
  }) =>
      _repository.register(
        name: name,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
        avatarName: avatarName,
      );
}

@injectable
class LoginWithGoogleUseCase {
  final AuthRepository _repository;

  LoginWithGoogleUseCase(this._repository);

  Future<Result<UserEntity>> call() => _repository.loginWithGoogle();
}

@injectable
class SignUpWithGoogleUseCase {
  final AuthRepository _repository;

  SignUpWithGoogleUseCase(this._repository);

  Future<Result<UserEntity>> call({required String phoneNumber}) =>
      _repository.signUpWithGoogle(phoneNumber: phoneNumber);
}

@injectable
class ResetPasswordUseCase {
  final AuthRepository _repository;

  ResetPasswordUseCase(this._repository);

  Future<Result<void>> call({required String email}) =>
      _repository.resetPassword(email: email);
}

@injectable
class SignOutUseCase {
  final AuthRepository _repository;

  SignOutUseCase(this._repository);

  Future<Result<void>> call() => _repository.signOut();
}
