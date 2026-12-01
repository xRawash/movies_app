import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/sources/api_constants.dart';
import 'package:movies_app/features/movies/data/models/movie_model.dart';

abstract class MovieRemoteDataSource {
  Future<List<MovieModel>> getHomeMovies();
  Future<List<MovieModel>> getMoviesByGenre(String genre);
  Future<List<MovieModel>> searchMovies(String query);
  Future<MovieModel> getMovieDetails(int movieId);
}

@LazySingleton(as: MovieRemoteDataSource)
class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final http.Client _client;

  MovieRemoteDataSourceImpl(this._client);

  Future<Map<String, dynamic>> _getJson(Uri url) async {
    final response =
        await _client.get(url).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw HttpException('Failed to load data (${response.statusCode})');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid response format');
    }
    if (decoded['status'] != 'ok') {
      throw HttpException(
        decoded['status_message']?.toString() ?? 'Failed to load movies',
      );
    }
    return decoded;
  }

  List<MovieModel> _parseMoviesList(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    final rawMovies = data?['movies'] as List<dynamic>? ?? const [];
    return rawMovies
        .whereType<Map<String, dynamic>>()
        .map(MovieModel.fromJson)
        .toList();
  }

  @override
  Future<List<MovieModel>> getHomeMovies() async {
    final url = Uri.https(
      ApiConstants.ytsAuthority,
      ApiConstants.listMoviesEndpoint,
    );
    final json = await _getJson(url);
    return _parseMoviesList(json);
  }

  @override
  Future<List<MovieModel>> getMoviesByGenre(String genre) async {
    final url = Uri.https(
      ApiConstants.ytsAuthority,
      ApiConstants.listMoviesEndpoint,
      {'genre': genre},
    );
    final json = await _getJson(url);
    return _parseMoviesList(json);
  }

  @override
  Future<List<MovieModel>> searchMovies(String query) async {
    final url = Uri.https(
      ApiConstants.ytsAuthority,
      ApiConstants.listMoviesEndpoint,
      {'query_term': query},
    );
    final json = await _getJson(url);
    return _parseMoviesList(json);
  }

  @override
  Future<MovieModel> getMovieDetails(int movieId) async {
    final idStr = movieId.toString();
    final url = Uri.https(
      ApiConstants.ytsAuthority,
      ApiConstants.movieDetailsEndpoint,
      {
        'movie_id': idStr,
        'with_images': 'true',
        'with_cast': 'true',
      },
    );
    final json = await _getJson(url);
    final data = json['data'] as Map<String, dynamic>?;
    final movieJson = data?['movie'] as Map<String, dynamic>?;
    if (movieJson == null) {
      throw const HttpException('Movie details not found');
    }

    final movie = MovieModel.fromJson(movieJson);
    List<MovieModel> similar = const [];
    try {
      final suggestionsUrl = Uri.https(
        ApiConstants.ytsAuthority,
        ApiConstants.movieSuggestionsEndpoint,
        {'movie_id': idStr},
      );
      final suggestionsJson = await _getJson(suggestionsUrl);
      similar = _parseMoviesList(suggestionsJson);
    } catch (_) {
      similar = const [];
    }

    return MovieModel.fromEntity(movie.copyWith(similarMovies: similar));
  }
}
