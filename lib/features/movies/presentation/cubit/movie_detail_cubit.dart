import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/domain/use_cases/movie_use_cases.dart';
import 'package:movies_app/features/torrent_player/domain/entities/playback_progress_entity.dart';
import 'package:movies_app/features/torrent_player/domain/use_cases/torrent_player_use_cases.dart';

enum MovieDetailStatus { initial, loading, loaded, error }

class MovieDetailState extends Equatable {
  final MovieDetailStatus status;
  final MovieEntity? movie;
  final PlaybackProgressEntity? playbackProgress;
  final String? errorMessage;

  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.movie,
    this.playbackProgress,
    this.errorMessage,
  });

  bool get isLoading => status == MovieDetailStatus.loading;

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    MovieEntity? movie,
    PlaybackProgressEntity? playbackProgress,
    bool clearPlaybackProgress = false,
    String? errorMessage,
  }) {
    return MovieDetailState(
      status: status ?? this.status,
      movie: movie ?? this.movie,
      playbackProgress: clearPlaybackProgress
          ? null
          : (playbackProgress ?? this.playbackProgress),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, movie, playbackProgress, errorMessage];
}

@injectable
class MovieDetailCubit extends Cubit<MovieDetailState> {
  final GetMovieDetailsUseCase _getMovieDetailsUseCase;
  final GetMoviePlaybackProgressUseCase _getMoviePlaybackProgressUseCase;
  int _requestId = 0;

  MovieDetailCubit(
    this._getMovieDetailsUseCase,
    this._getMoviePlaybackProgressUseCase,
  ) : super(const MovieDetailState());

  Future<void> getMovieDetails(int movieId) async {
    final currentRequestId = ++_requestId;
    final progress = _getMoviePlaybackProgressUseCase(movieId);
    emit(state.copyWith(
      status: MovieDetailStatus.loading,
      playbackProgress: progress,
      clearPlaybackProgress: progress == null,
    ));

    final result = await _getMovieDetailsUseCase(movieId);
    if (isClosed || currentRequestId != _requestId) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: MovieDetailStatus.loaded,
          movie: data,
          playbackProgress: _getMoviePlaybackProgressUseCase(movieId),
          clearPlaybackProgress:
              _getMoviePlaybackProgressUseCase(movieId) == null,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: MovieDetailStatus.error,
          errorMessage: failure.message,
        ));
    }
  }

  void refreshPlaybackProgress(int movieId) {
    final progress = _getMoviePlaybackProgressUseCase(movieId);
    emit(state.copyWith(
      playbackProgress: progress,
      clearPlaybackProgress: progress == null,
    ));
  }
}
