import 'package:movies_app/features/movies/domain/entities/cast_entity.dart';

class CastModel extends CastEntity {
  const CastModel({
    required super.name,
    required super.characterName,
    super.imageUrl,
    super.imdbCode,
  });

  factory CastModel.fromJson(Map<String, dynamic> json) {
    return CastModel(
      name: json['name']?.toString() ?? '',
      characterName: json['character_name']?.toString() ?? '',
      imageUrl: json['url_small_image']?.toString(),
      imdbCode: json['imdb_code']?.toString(),
    );
  }

  factory CastModel.fromEntity(CastEntity entity) {
    return CastModel(
      name: entity.name,
      characterName: entity.characterName,
      imageUrl: entity.imageUrl,
      imdbCode: entity.imdbCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'character_name': characterName,
      'url_small_image': imageUrl,
      'imdb_code': imdbCode,
    };
  }
}
