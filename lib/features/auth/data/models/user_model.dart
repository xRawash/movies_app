import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/movies/data/models/movie_model.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    super.avatarName,
    super.wishListMovies,
    super.watchedMovies,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawWatchList = json['watchList'] as List<dynamic>? ?? const [];
    final rawHistory = json['history'] as List<dynamic>? ?? const [];

    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      avatarName: json['avatar']?.toString() ?? 'default',
      wishListMovies: rawWatchList
          .whereType<Map<String, dynamic>>()
          .map(MovieModel.fromJson)
          .toList(),
      watchedMovies: rawHistory
          .whereType<Map<String, dynamic>>()
          .map(MovieModel.fromJson)
          .toList(),
    );
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      phone: entity.phone,
      avatarName: entity.avatarName,
      wishListMovies: entity.wishListMovies,
      watchedMovies: entity.watchedMovies,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatarName,
      'watchList':
          wishListMovies.map((e) => MovieModel.fromEntity(e).toJson()).toList(),
      'history':
          watchedMovies.map((e) => MovieModel.fromEntity(e).toJson()).toList(),
    };
  }
}
