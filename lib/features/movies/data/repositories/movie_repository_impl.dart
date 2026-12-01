import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/movies/data/data_sources/movie_remote_data_source.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/domain/repositories/movie_repository.dart';

@LazySingleton(as: MovieRepository)
class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource _remoteDataSource;

  MovieRepositoryImpl(this._remoteDataSource);

  Failure _mapException(Object e) {
    if (e is SocketException) {
      return const NetworkFailure('No internet connection');
    }
    if (e is TimeoutException) {
      return const NetworkFailure('Request timed out');
    }
    if (e is FormatException) {
      return const ServerFailure('Invalid response format');
    }
    if (e is HttpException) {
      return ServerFailure(e.message);
    }
    return UnknownFailure(e.toString().replaceFirst('Exception: ', ''));
  }

  @override
  Future<Result<List<MovieEntity>>> getHomeMovies() async {
    try {
      final movies = await _remoteDataSource.getHomeMovies();
      return Success(movies);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<List<MovieEntity>>> getMoviesByGenre(String genre) async {
    try {
      final movies = await _remoteDataSource.getMoviesByGenre(genre);
      return Success(movies);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<List<MovieEntity>>> searchMovies(String query) async {
    try {
      final movies = await _remoteDataSource.searchMovies(query);
      return Success(movies);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<MovieEntity>> getMovieDetails(int movieId) async {
    try {
      final movie = await _remoteDataSource.getMovieDetails(movieId);
      return Success(movie);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }
}
