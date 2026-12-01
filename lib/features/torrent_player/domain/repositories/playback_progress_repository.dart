import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/torrent_player/domain/entities/playback_progress_entity.dart';

abstract class PlaybackProgressRepository {
  int getResumePositionMs({
    required int movieId,
    required String torrentId,
  });

  PlaybackProgressEntity? getMoviePlaybackProgress(int movieId);

  Future<Result<void>> saveResumePositionMs({
    required int movieId,
    required String torrentId,
    required int positionMs,
    required int durationMs,
  });
}
