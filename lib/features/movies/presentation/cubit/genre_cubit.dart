import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/domain/use_cases/movie_use_cases.dart';

enum GenreStatus { initial, loading, loaded, error }

class GenreState extends Equatable {
  final GenreStatus status;
  final List<MovieEntity> movies;
  final String? errorMessage;

  const GenreState({
    this.status = GenreStatus.initial,
    this.movies = const [],
    this.errorMessage,
  });

  bool get isLoading => status == GenreStatus.loading;

  GenreState copyWith({
    GenreStatus? status,
    List<MovieEntity>? movies,
    String? errorMessage,
  }) {
    return GenreState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, movies, errorMessage];
}

@injectable
class GenreCubit extends Cubit<GenreState> {
  final GetMoviesByGenreUseCase _getMoviesByGenreUseCase;
  int _requestId = 0;

  GenreCubit(this._getMoviesByGenreUseCase) : super(const GenreState());

  Future<void> loadMoviesByGenre(String genre) async {
    final currentRequestId = ++_requestId;
    emit(state.copyWith(status: GenreStatus.loading));

    final result = await _getMoviesByGenreUseCase(genre);
    if (isClosed || currentRequestId != _requestId) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: GenreStatus.loaded,
          movies: data,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: GenreStatus.error,
          errorMessage: failure.message,
        ));
    }
  }
}
