import 'package:equatable/equatable.dart';

class CastEntity extends Equatable {
  final String name;
  final String characterName;
  final String? imageUrl;
  final String? imdbCode;

  const CastEntity({
    required this.name,
    required this.characterName,
    this.imageUrl,
    this.imdbCode,
  });

  CastEntity copyWith({
    String? name,
    String? characterName,
    String? imageUrl,
    String? imdbCode,
  }) {
    return CastEntity(
      name: name ?? this.name,
      characterName: characterName ?? this.characterName,
      imageUrl: imageUrl ?? this.imageUrl,
      imdbCode: imdbCode ?? this.imdbCode,
    );
  }

  @override
  List<Object?> get props => [name, characterName, imageUrl, imdbCode];
}
