import 'package:equatable/equatable.dart';
import 'package:movies_app/features/movies/domain/entities/cast_entity.dart';
import 'package:movies_app/features/movies/domain/entities/torrent_entity.dart';

class MovieEntity extends Equatable {
  final int id;
  final String? imdbCode;
  final String title;
  final int year;
  final double rating;
  final int runtime;
  final int likeCount;
  final List<String> genres;
  final String descriptionFull;
  final String? backgroundImage;
  final String? mediumCoverImage;
  final String? largeCoverImage;
  final List<String> mediumScreenshotImages;
  final List<CastEntity> cast;
  final List<TorrentEntity> torrents;
  final List<MovieEntity> similarMovies;

  const MovieEntity({
    required this.id,
    this.imdbCode,
    required this.title,
    this.year = 0,
    this.rating = 0.0,
    this.runtime = 0,
    this.likeCount = 0,
    this.genres = const [],
    this.descriptionFull = '',
    this.backgroundImage,
    this.mediumCoverImage,
    this.largeCoverImage,
    this.mediumScreenshotImages = const [],
    this.cast = const [],
    this.torrents = const [],
    this.similarMovies = const [],
  });

  MovieEntity copyWith({
    int? id,
    String? imdbCode,
    String? title,
    int? year,
    double? rating,
    int? runtime,
    int? likeCount,
    List<String>? genres,
    String? descriptionFull,
    String? backgroundImage,
    String? mediumCoverImage,
    String? largeCoverImage,
    List<String>? mediumScreenshotImages,
    List<CastEntity>? cast,
    List<TorrentEntity>? torrents,
    List<MovieEntity>? similarMovies,
  }) {
    return MovieEntity(
      id: id ?? this.id,
      imdbCode: imdbCode ?? this.imdbCode,
      title: title ?? this.title,
      year: year ?? this.year,
      rating: rating ?? this.rating,
      runtime: runtime ?? this.runtime,
      likeCount: likeCount ?? this.likeCount,
      genres: genres ?? this.genres,
      descriptionFull: descriptionFull ?? this.descriptionFull,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      mediumCoverImage: mediumCoverImage ?? this.mediumCoverImage,
      largeCoverImage: largeCoverImage ?? this.largeCoverImage,
      mediumScreenshotImages:
          mediumScreenshotImages ?? this.mediumScreenshotImages,
      cast: cast ?? this.cast,
      torrents: torrents ?? this.torrents,
      similarMovies: similarMovies ?? this.similarMovies,
    );
  }

  @override
  List<Object?> get props => [
        id,
        imdbCode,
        title,
        year,
        rating,
        runtime,
        likeCount,
        genres,
        descriptionFull,
        backgroundImage,
        mediumCoverImage,
        largeCoverImage,
        mediumScreenshotImages,
        cast,
        torrents,
        similarMovies,
      ];
}
