import 'package:equatable/equatable.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatarName;
  final List<MovieEntity> wishListMovies;
  final List<MovieEntity> watchedMovies;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarName = 'default',
    this.wishListMovies = const [],
    this.watchedMovies = const [],
  });

  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatarName,
    List<MovieEntity>? wishListMovies,
    List<MovieEntity>? watchedMovies,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarName: avatarName ?? this.avatarName,
      wishListMovies: wishListMovies ?? this.wishListMovies,
      watchedMovies: watchedMovies ?? this.watchedMovies,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        avatarName,
        wishListMovies,
        watchedMovies,
      ];
}
