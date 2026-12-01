import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/profile/data/data_sources/profile_remote_data_source.dart';
import 'package:movies_app/features/profile/domain/repositories/profile_repository.dart';

@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;

  ProfileRepositoryImpl(this._remoteDataSource);

  Failure _mapException(Object e) {
    if (e is TimeoutException) {
      return const NetworkFailure('Request timed out. Please try again.');
    }
    if (e is FirebaseAuthException) {
      if (e.code == 'requires-recent-login') {
        return const AuthFailure(
          'Please sign in again before deleting your account.',
          code: 'requires-recent-login',
        );
      }
      return AuthFailure(e.message ?? 'Authentication error.', code: e.code);
    }
    if (e is FirebaseException) {
      return ServerFailure(
        e.message ?? 'Something went wrong. Please try again.',
        code: e.code,
      );
    }
    return UnknownFailure(e.toString().replaceFirst('Exception: ', ''));
  }

  @override
  Future<Result<UserEntity>> updateProfile({
    required UserEntity currentUser,
    required String name,
    required String phone,
    required String avatarSeed,
  }) async {
    try {
      final updated = await _remoteDataSource.updateProfile(
        currentUser: currentUser,
        name: name,
        phone: phone,
        avatarSeed: avatarSeed,
      );
      return Success(updated);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<void>> deleteAccount() async {
    try {
      await _remoteDataSource.deleteAccount();
      return const Success(null);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<UserEntity>> addMovieToWishList({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) async {
    try {
      final updated = await _remoteDataSource.addMovieToWishList(
        currentUser: currentUser,
        movie: movie,
      );
      return Success(updated);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<UserEntity>> removeMovieFromWishList({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) async {
    try {
      final updated = await _remoteDataSource.removeMovieFromWishList(
        currentUser: currentUser,
        movie: movie,
      );
      return Success(updated);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<UserEntity>> addMovieToHistory({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) async {
    try {
      final updated = await _remoteDataSource.addMovieToHistory(
        currentUser: currentUser,
        movie: movie,
      );
      return Success(updated);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }
}
