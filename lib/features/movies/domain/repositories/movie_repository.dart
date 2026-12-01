import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';

abstract class MovieRepository {
  Future<Result<List<MovieEntity>>> getHomeMovies();
  Future<Result<List<MovieEntity>>> getMoviesByGenre(String genre);
  Future<Result<List<MovieEntity>>> searchMovies(String query);
  Future<Result<MovieEntity>> getMovieDetails(int movieId);
}
