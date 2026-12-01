import 'package:movies_app/features/movies/data/models/cast_model.dart';
import 'package:movies_app/features/movies/data/models/torrent_model.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';

class MovieModel extends MovieEntity {
  const MovieModel({
    required super.id,
    super.imdbCode,
    required super.title,
    super.year,
    super.rating,
    super.runtime,
    super.likeCount,
    super.genres,
    super.descriptionFull,
    super.backgroundImage,
    super.mediumCoverImage,
    super.largeCoverImage,
    super.mediumScreenshotImages,
    super.cast,
    super.torrents,
    super.similarMovies,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final screenshots = <String>[
      if (json['medium_screenshot_image1'] != null &&
          json['medium_screenshot_image1'].toString().isNotEmpty)
        json['medium_screenshot_image1'].toString(),
      if (json['medium_screenshot_image2'] != null &&
          json['medium_screenshot_image2'].toString().isNotEmpty)
        json['medium_screenshot_image2'].toString(),
      if (json['medium_screenshot_image3'] != null &&
          json['medium_screenshot_image3'].toString().isNotEmpty)
        json['medium_screenshot_image3'].toString(),
    ];

    final rawCast = json['cast'] as List<dynamic>?;
    final rawTorrents = json['torrents'] as List<dynamic>?;
    final rawGenres = json['genres'] as List<dynamic>?;

    return MovieModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      imdbCode: json['imdb_code']?.toString(),
      title: json['title']?.toString() ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      runtime: (json['runtime'] as num?)?.toInt() ?? 0,
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      genres: rawGenres?.map((e) => e.toString()).toList() ?? const [],
      descriptionFull: json['description_full']?.toString() ??
          json['summary']?.toString() ??
          '',
      backgroundImage: json['background_image']?.toString(),
      mediumCoverImage: json['medium_cover_image']?.toString(),
      largeCoverImage: json['large_cover_image']?.toString(),
      mediumScreenshotImages: screenshots,
      cast: rawCast
              ?.whereType<Map<String, dynamic>>()
              .map(CastModel.fromJson)
              .toList() ??
          const [],
      torrents: rawTorrents
              ?.whereType<Map<String, dynamic>>()
              .map(TorrentModel.fromJson)
              .toList() ??
          const [],
    );
  }

  factory MovieModel.fromEntity(MovieEntity entity) {
    return MovieModel(
      id: entity.id,
      imdbCode: entity.imdbCode,
      title: entity.title,
      year: entity.year,
      rating: entity.rating,
      runtime: entity.runtime,
      likeCount: entity.likeCount,
      genres: entity.genres,
      descriptionFull: entity.descriptionFull,
      backgroundImage: entity.backgroundImage,
      mediumCoverImage: entity.mediumCoverImage,
      largeCoverImage: entity.largeCoverImage,
      mediumScreenshotImages: entity.mediumScreenshotImages,
      cast: entity.cast,
      torrents: entity.torrents,
      similarMovies: entity.similarMovies,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imdb_code': imdbCode,
      'title': title,
      'year': year,
      'rating': rating,
      'runtime': runtime,
      'like_count': likeCount,
      'genres': genres,
      'description_full': descriptionFull,
      'background_image': backgroundImage,
      'medium_cover_image': mediumCoverImage,
      'large_cover_image': largeCoverImage,
      'medium_screenshot_image1':
          mediumScreenshotImages.isNotEmpty ? mediumScreenshotImages[0] : null,
      'medium_screenshot_image2':
          mediumScreenshotImages.length > 1 ? mediumScreenshotImages[1] : null,
      'medium_screenshot_image3':
          mediumScreenshotImages.length > 2 ? mediumScreenshotImages[2] : null,
      'cast': cast.map((e) => CastModel.fromEntity(e).toJson()).toList(),
      'torrents':
          torrents.map((e) => TorrentModel.fromEntity(e).toJson()).toList(),
    };
  }
}
