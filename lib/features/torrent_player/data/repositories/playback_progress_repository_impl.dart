import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/torrent_player/data/data_sources/playback_progress_local_data_source.dart';
import 'package:movies_app/features/torrent_player/domain/entities/playback_progress_entity.dart';
import 'package:movies_app/features/torrent_player/domain/repositories/playback_progress_repository.dart';

@LazySingleton(as: PlaybackProgressRepository)
class PlaybackProgressRepositoryImpl implements PlaybackProgressRepository {
  final PlaybackProgressLocalDataSource _localDataSource;

  PlaybackProgressRepositoryImpl(this._localDataSource);

  @override
  int getResumePositionMs({
    required int movieId,
    required String torrentId,
  }) {
    return _localDataSource.getResumePositionMs(
      movieId: movieId,
      torrentId: torrentId,
    );
  }

  @override
  PlaybackProgressEntity? getMoviePlaybackProgress(int movieId) {
    return _localDataSource.getMoviePlaybackProgress(movieId);
  }

  @override
  Future<Result<void>> saveResumePositionMs({
    required int movieId,
    required String torrentId,
    required int positionMs,
    required int durationMs,
  }) async {
    try {
      await _localDataSource.saveResumePositionMs(
        movieId: movieId,
        torrentId: torrentId,
        positionMs: positionMs,
        durationMs: durationMs,
      );
      return const Success(null);
    } catch (e) {
      return ErrorResult(CacheFailure(e.toString()));
    }
  }
}
