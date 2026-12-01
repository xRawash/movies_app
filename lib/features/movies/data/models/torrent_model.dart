import 'package:movies_app/features/movies/domain/entities/torrent_entity.dart';

class TorrentModel extends TorrentEntity {
  const TorrentModel({
    super.url,
    required super.hash,
    required super.quality,
    super.type,
    super.size,
    super.seeds,
    super.peers,
  });

  factory TorrentModel.fromJson(Map<String, dynamic> json) {
    return TorrentModel(
      url: json['url']?.toString(),
      hash: json['hash']?.toString() ?? '',
      quality: json['quality']?.toString() ?? '',
      type: json['type']?.toString(),
      size: json['size']?.toString(),
      seeds: (json['seeds'] as num?)?.toInt(),
      peers: (json['peers'] as num?)?.toInt(),
    );
  }

  factory TorrentModel.fromEntity(TorrentEntity entity) {
    return TorrentModel(
      url: entity.url,
      hash: entity.hash,
      quality: entity.quality,
      type: entity.type,
      size: entity.size,
      seeds: entity.seeds,
      peers: entity.peers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'hash': hash,
      'quality': quality,
      'type': type,
      'size': size,
      'seeds': seeds,
      'peers': peers,
    };
  }
}
