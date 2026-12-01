import 'package:equatable/equatable.dart';

class TorrentEntity extends Equatable {
  final String? url;
  final String hash;
  final String quality;
  final String? type;
  final String? size;
  final int? seeds;
  final int? peers;

  const TorrentEntity({
    this.url,
    required this.hash,
    required this.quality,
    this.type,
    this.size,
    this.seeds,
    this.peers,
  });

  TorrentEntity copyWith({
    String? url,
    String? hash,
    String? quality,
    String? type,
    String? size,
    int? seeds,
    int? peers,
  }) {
    return TorrentEntity(
      url: url ?? this.url,
      hash: hash ?? this.hash,
      quality: quality ?? this.quality,
      type: type ?? this.type,
      size: size ?? this.size,
      seeds: seeds ?? this.seeds,
      peers: peers ?? this.peers,
    );
  }

  @override
  List<Object?> get props => [url, hash, quality, type, size, seeds, peers];
}
