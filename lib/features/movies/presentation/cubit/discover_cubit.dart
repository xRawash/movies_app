import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/core/sources/genres_ids.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/domain/use_cases/movie_use_cases.dart';

enum DiscoverStatus { initial, loading, loaded, error }

class DiscoverState extends Equatable {
  final DiscoverStatus status;
  final String selectedGenre;
  final List<MovieEntity> movies;
  final String? errorMessage;

  const DiscoverState({
    this.status = DiscoverStatus.initial,
    this.selectedGenre = 'action',
    this.movies = const [],
    this.errorMessage,
  });

  bool get isLoading => status == DiscoverStatus.loading;

  DiscoverState copyWith({
    DiscoverStatus? status,
    String? selectedGenre,
    List<MovieEntity>? movies,
    String? errorMessage,
  }) {
    return DiscoverState(
      status: status ?? this.status,
      selectedGenre: selectedGenre ?? this.selectedGenre,
      movies: movies ?? this.movies,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, selectedGenre, movies, errorMessage];
}

@injectable
class DiscoverCubit extends Cubit<DiscoverState> {
  final GetMoviesByGenreUseCase _getMoviesByGenreUseCase;
  int _requestId = 0;

  DiscoverCubit(this._getMoviesByGenreUseCase)
      : super(DiscoverState(selectedGenre: GenresIds.genres.first));

  Future<void> loadMoviesByGenre(String genre) async {
    final currentRequestId = ++_requestId;
    emit(state.copyWith(
      status: DiscoverStatus.loading,
      selectedGenre: genre,
      movies: const [],
    ));

    final result = await _getMoviesByGenreUseCase(genre);
    if (isClosed || currentRequestId != _requestId) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: DiscoverStatus.loaded,
          movies: data,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: DiscoverStatus.error,
          errorMessage: failure.message,
        ));
    }
  }
}
