import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/sources/api_constants.dart';
import 'package:movies_app/features/torrent_player/data/models/subtitle_model.dart';
import 'package:movies_app/features/torrent_player/domain/entities/subtitle_entity.dart';
import 'package:path_provider/path_provider.dart';

abstract class SubtitleRemoteDataSource {
  Future<List<SubtitleModel>> searchSubtitles({
    required String title,
    required int year,
    String? imdbId,
    required String language,
  });

  Future<String> downloadSubtitle(SubtitleEntity subtitle);
}

@LazySingleton(as: SubtitleRemoteDataSource)
class SubtitleRemoteDataSourceImpl implements SubtitleRemoteDataSource {
  final http.Client _client;

  SubtitleRemoteDataSourceImpl(this._client);

  @override
  Future<List<SubtitleModel>> searchSubtitles({
    required String title,
    required int year,
    String? imdbId,
    required String language,
  }) async {
    if (ApiConstants.subdlApiKey.isEmpty) {
      throw Exception('SubDL API key is missing.');
    }

    if ((imdbId == null || imdbId.isEmpty) && title.trim().isEmpty) {
      throw Exception('Movie title or IMDb ID is required.');
    }

    final queryParameters = <String, String>{
      'api_key': ApiConstants.subdlApiKey,
      'type': 'movie',
      'languages': language,
      'subs_per_page': '30',
    };

    if (imdbId != null && imdbId.isNotEmpty) {
      queryParameters['imdb_id'] = imdbId;
    } else {
      queryParameters['film_name'] = title;
      if (year > 0) {
        queryParameters['year'] = year.toString();
      }
    }

    final uri = Uri.parse('${ApiConstants.subdlBaseUrl}/subtitles')
        .replace(queryParameters: queryParameters);

    final response =
        await _client.get(uri).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw HttpException('Subtitle search failed: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (json['status'] != true) {
      throw Exception(json['error']?.toString() ?? 'Subtitle search failed.');
    }

    final subtitles = json['subtitles'] as List<dynamic>? ?? const [];

    return subtitles
        .whereType<Map<String, dynamic>>()
        .map(SubtitleModel.fromJson)
        .where(
          (subtitle) =>
              subtitle.downloadUrl.isNotEmpty &&
              subtitle.format.toLowerCase() == 'srt',
        )
        .toList();
  }

  @override
  Future<String> downloadSubtitle(SubtitleEntity subtitle) async {
    final uri = Uri.parse(ApiConstants.subdlDownloadBaseUrl)
        .resolve(subtitle.downloadUrl);

    final response =
        await _client.get(uri).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw HttpException('Subtitle download failed: ${response.statusCode}');
    }

    final directory = await getApplicationSupportDirectory();
    final subtitleDirectory = Directory('${directory.path}/subtitles');
    await subtitleDirectory.create(recursive: true);

    final bytes = response.bodyBytes;
    final isZip = bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B;

    if (!isZip) {
      final outputFile = File(
        '${subtitleDirectory.path}/subtitle_${DateTime.now().microsecondsSinceEpoch}.srt',
      );
      await outputFile.writeAsBytes(bytes, flush: true);
      return outputFile.path;
    }

    final decodedArchive = ZipDecoder().decodeBytes(bytes);
    final subtitleFiles = decodedArchive.files
        .where((file) => file.isFile && file.name.toLowerCase().endsWith('.srt'))
        .toList();

    if (subtitleFiles.isEmpty) {
      throw Exception('No SRT file found in the downloaded archive.');
    }

    final selectedFile = subtitleFiles.first;
    final outputFile = File(
      '${subtitleDirectory.path}/subtitle_${DateTime.now().microsecondsSinceEpoch}.srt',
    );
    await outputFile.writeAsBytes(selectedFile.content as List<int>, flush: true);
    return outputFile.path;
  }
}
