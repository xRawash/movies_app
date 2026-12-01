import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/torrent_player/data/data_sources/subtitle_remote_data_source.dart';
import 'package:movies_app/features/torrent_player/domain/entities/subtitle_entity.dart';
import 'package:movies_app/features/torrent_player/domain/repositories/subtitle_repository.dart';

@LazySingleton(as: SubtitleRepository)
class SubtitleRepositoryImpl implements SubtitleRepository {
  final SubtitleRemoteDataSource _remoteDataSource;

  SubtitleRepositoryImpl(this._remoteDataSource);

  Failure _mapException(Object e) {
    if (e is SocketException) {
      return const NetworkFailure('No internet connection');
    }
    if (e is TimeoutException) {
      return const NetworkFailure('Request timed out');
    }
    if (e is HttpException) {
      return SubtitleFailure(e.message);
    }
    return SubtitleFailure(e.toString().replaceFirst('Exception: ', ''));
  }

  @override
  Future<Result<List<SubtitleEntity>>> searchSubtitles({
    required String title,
    required int year,
    String? imdbId,
    required String language,
  }) async {
    try {
      final results = await _remoteDataSource.searchSubtitles(
        title: title,
        year: year,
        imdbId: imdbId,
        language: language,
      );
      return Success(results);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }

  @override
  Future<Result<String>> downloadSubtitle(SubtitleEntity subtitle) async {
    try {
      final path = await _remoteDataSource.downloadSubtitle(subtitle);
      return Success(path);
    } catch (e) {
      return ErrorResult(_mapException(e));
    }
  }
}
