import 'package:injectable/injectable.dart';
import 'package:movies_app/features/torrent_player/domain/entities/playback_progress_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class PlaybackProgressLocalDataSource {
  int getResumePositionMs({
    required int movieId,
    required String torrentId,
  });

  PlaybackProgressEntity? getMoviePlaybackProgress(int movieId);

  Future<void> saveResumePositionMs({
    required int movieId,
    required String torrentId,
    required int positionMs,
    required int durationMs,
  });
}

@LazySingleton(as: PlaybackProgressLocalDataSource)
class PlaybackProgressLocalDataSourceImpl
    implements PlaybackProgressLocalDataSource {
  final SharedPreferences _prefs;

  PlaybackProgressLocalDataSourceImpl(this._prefs);

  String _torrentResumeKey(String torrentId) => 'resume_$torrentId';
  String _movieResumeKey(int movieId) => 'movie_resume_$movieId';
  String _movieDurationKey(int movieId) => 'movie_duration_$movieId';

  @override
  int getResumePositionMs({
    required int movieId,
    required String torrentId,
  }) {
    final byTorrent = _prefs.getInt(_torrentResumeKey(torrentId));
    if (byTorrent != null && byTorrent > 0) return byTorrent;
    return _prefs.getInt(_movieResumeKey(movieId)) ?? 0;
  }

  @override
  PlaybackProgressEntity? getMoviePlaybackProgress(int movieId) {
    final positionMs = _prefs.getInt(_movieResumeKey(movieId)) ?? 0;
    if (positionMs <= 0) return null;
    final durationMs = _prefs.getInt(_movieDurationKey(movieId)) ?? 0;
    return PlaybackProgressEntity(
      positionMs: positionMs,
      durationMs: durationMs,
    );
  }

  @override
  Future<void> saveResumePositionMs({
    required int movieId,
    required String torrentId,
    required int positionMs,
    required int durationMs,
  }) async {
    final nearEnd = durationMs > 0 && (durationMs - positionMs) < 10000;
    if (nearEnd) {
      await _prefs.remove(_torrentResumeKey(torrentId));
      await _prefs.remove(_movieResumeKey(movieId));
      await _prefs.remove(_movieDurationKey(movieId));
    } else if (positionMs > 0) {
      await _prefs.setInt(_torrentResumeKey(torrentId), positionMs);
      await _prefs.setInt(_movieResumeKey(movieId), positionMs);
      if (durationMs > 0) {
        await _prefs.setInt(_movieDurationKey(movieId), durationMs);
      }
    }
  }
}
