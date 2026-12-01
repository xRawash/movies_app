import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/torrent_player/domain/entities/subtitle_entity.dart';

abstract class SubtitleRepository {
  Future<Result<List<SubtitleEntity>>> searchSubtitles({
    required String title,
    required int year,
    String? imdbId,
    required String language,
  });

  Future<Result<String>> downloadSubtitle(SubtitleEntity subtitle);
}
