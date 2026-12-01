import 'package:movies_app/features/torrent_player/domain/entities/subtitle_entity.dart';

class SubtitleModel extends SubtitleEntity {
  const SubtitleModel({
    required super.name,
    required super.releaseName,
    required super.language,
    required super.downloadUrl,
    required super.format,
    required super.hearingImpaired,
  });

  factory SubtitleModel.fromJson(Map<String, dynamic> json) {
    return SubtitleModel(
      name: json['name']?.toString() ?? 'Subtitle',
      releaseName: json['release_name']?.toString() ?? '',
      language: json['language']?.toString() ?? '',
      downloadUrl: json['url']?.toString() ?? '',
      format: json['format']?.toString() ?? 'srt',
      hearingImpaired: json['hi'] == true,
    );
  }
}
