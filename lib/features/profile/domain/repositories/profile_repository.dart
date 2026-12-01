import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';

abstract class ProfileRepository {
  Future<Result<UserEntity>> updateProfile({
    required UserEntity currentUser,
    required String name,
    required String phone,
    required String avatarSeed,
  });

  Future<Result<void>> deleteAccount();

  Future<Result<UserEntity>> addMovieToWishList({
    required UserEntity currentUser,
    required MovieEntity movie,
  });

  Future<Result<UserEntity>> removeMovieFromWishList({
    required UserEntity currentUser,
    required MovieEntity movie,
  });

  Future<Result<UserEntity>> addMovieToHistory({
    required UserEntity currentUser,
    required MovieEntity movie,
  });
}
