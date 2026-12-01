import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/domain/repositories/movie_repository.dart';

@injectable
class GetHomeMoviesUseCase {
  final MovieRepository _repository;

  GetHomeMoviesUseCase(this._repository);

  Future<Result<List<MovieEntity>>> call() => _repository.getHomeMovies();
}

@injectable
class GetMoviesByGenreUseCase {
  final MovieRepository _repository;

  GetMoviesByGenreUseCase(this._repository);

  Future<Result<List<MovieEntity>>> call(String genre) =>
      _repository.getMoviesByGenre(genre);
}

@injectable
class SearchMoviesUseCase {
  final MovieRepository _repository;

  SearchMoviesUseCase(this._repository);

  Future<Result<List<MovieEntity>>> call(String query) =>
      _repository.searchMovies(query);
}

@injectable
class GetMovieDetailsUseCase {
  final MovieRepository _repository;

  GetMovieDetailsUseCase(this._repository);

  Future<Result<MovieEntity>> call(int movieId) =>
      _repository.getMovieDetails(movieId);
}
