import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/torrent_player/domain/entities/playback_progress_entity.dart';
import 'package:movies_app/features/torrent_player/domain/entities/subtitle_entity.dart';
import 'package:movies_app/features/torrent_player/domain/repositories/playback_progress_repository.dart';
import 'package:movies_app/features/torrent_player/domain/repositories/subtitle_repository.dart';

@injectable
class SearchSubtitlesUseCase {
  final SubtitleRepository _repository;

  SearchSubtitlesUseCase(this._repository);

  Future<Result<List<SubtitleEntity>>> call({
    required String title,
    required int year,
    String? imdbId,
    required String language,
  }) =>
      _repository.searchSubtitles(
        title: title,
        year: year,
        imdbId: imdbId,
        language: language,
      );
}

@injectable
class DownloadSubtitleUseCase {
  final SubtitleRepository _repository;

  DownloadSubtitleUseCase(this._repository);

  Future<Result<String>> call(SubtitleEntity subtitle) =>
      _repository.downloadSubtitle(subtitle);
}

@injectable
class GetResumePositionUseCase {
  final PlaybackProgressRepository _repository;

  GetResumePositionUseCase(this._repository);

  int call({required int movieId, required String torrentId}) =>
      _repository.getResumePositionMs(movieId: movieId, torrentId: torrentId);
}

@injectable
class GetMoviePlaybackProgressUseCase {
  final PlaybackProgressRepository _repository;

  GetMoviePlaybackProgressUseCase(this._repository);

  PlaybackProgressEntity? call(int movieId) =>
      _repository.getMoviePlaybackProgress(movieId);
}

@injectable
class SaveResumePositionUseCase {
  final PlaybackProgressRepository _repository;

  SaveResumePositionUseCase(this._repository);

  Future<Result<void>> call({
    required int movieId,
    required String torrentId,
    required int positionMs,
    required int durationMs,
  }) =>
      _repository.saveResumePositionMs(
        movieId: movieId,
        torrentId: torrentId,
        positionMs: positionMs,
        durationMs: durationMs,
      );
}
