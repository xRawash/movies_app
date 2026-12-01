import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/profile/domain/repositories/profile_repository.dart';

@injectable
class UpdateProfileUseCase {
  final ProfileRepository _repository;

  UpdateProfileUseCase(this._repository);

  Future<Result<UserEntity>> call({
    required UserEntity currentUser,
    required String name,
    required String phone,
    required String avatarSeed,
  }) =>
      _repository.updateProfile(
        currentUser: currentUser,
        name: name,
        phone: phone,
        avatarSeed: avatarSeed,
      );
}

@injectable
class DeleteAccountUseCase {
  final ProfileRepository _repository;

  DeleteAccountUseCase(this._repository);

  Future<Result<void>> call() => _repository.deleteAccount();
}

@injectable
class AddMovieToWishListUseCase {
  final ProfileRepository _repository;

  AddMovieToWishListUseCase(this._repository);

  Future<Result<UserEntity>> call({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) =>
      _repository.addMovieToWishList(currentUser: currentUser, movie: movie);
}

@injectable
class RemoveMovieFromWishListUseCase {
  final ProfileRepository _repository;

  RemoveMovieFromWishListUseCase(this._repository);

  Future<Result<UserEntity>> call({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) =>
      _repository.removeMovieFromWishList(
        currentUser: currentUser,
        movie: movie,
      );
}

@injectable
class AddMovieToHistoryUseCase {
  final ProfileRepository _repository;

  AddMovieToHistoryUseCase(this._repository);

  Future<Result<UserEntity>> call({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) =>
      _repository.addMovieToHistory(currentUser: currentUser, movie: movie);
}
