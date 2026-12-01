import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/sources/api_constants.dart';
import 'package:movies_app/features/auth/data/models/user_model.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/movies/data/models/movie_model.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel> updateProfile({
    required UserEntity currentUser,
    required String name,
    required String phone,
    required String avatarSeed,
  });

  Future<void> deleteAccount();

  Future<UserModel> addMovieToWishList({
    required UserEntity currentUser,
    required MovieEntity movie,
  });

  Future<UserModel> removeMovieFromWishList({
    required UserEntity currentUser,
    required MovieEntity movie,
  });

  Future<UserModel> addMovieToHistory({
    required UserEntity currentUser,
    required MovieEntity movie,
  });
}

@LazySingleton(as: ProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  ProfileRemoteDataSourceImpl(
    this._firebaseAuth,
    this._firestore,
    this._googleSignIn,
  );

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) =>
      _firestore.collection(ApiConstants.usersCollection).doc(userId);

  @override
  Future<UserModel> updateProfile({
    required UserEntity currentUser,
    required String name,
    required String phone,
    required String avatarSeed,
  }) async {
    await _userDoc(currentUser.id).update({
      'name': name,
      'phone': phone,
      'avatar': avatarSeed,
    }).timeout(const Duration(seconds: 10));

    return UserModel.fromEntity(
      currentUser.copyWith(
        name: name,
        phone: phone,
        avatarName: avatarSeed,
      ),
    );
  }

  @override
  Future<void> deleteAccount() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'No authenticated user found.',
      );
    }

    final isGoogleUser = firebaseUser.providerData
        .any((info) => info.providerId == 'google.com');
    final userId = firebaseUser.uid;

    await firebaseUser.delete();
    await _userDoc(userId).delete();

    if (isGoogleUser) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {
        // Ignore Google sign-out failure after account deletion.
      }
    }
  }

  @override
  Future<UserModel> addMovieToWishList({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) async {
    final exists = currentUser.wishListMovies.any((m) => m.id == movie.id);
    if (exists) {
      return UserModel.fromEntity(currentUser);
    }

    final updatedList = [...currentUser.wishListMovies, movie];
    await _userDoc(currentUser.id).update({
      'watchList':
          updatedList.map((e) => MovieModel.fromEntity(e).toJson()).toList(),
    });

    return UserModel.fromEntity(
      currentUser.copyWith(wishListMovies: updatedList),
    );
  }

  @override
  Future<UserModel> removeMovieFromWishList({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) async {
    final updatedList =
        currentUser.wishListMovies.where((m) => m.id != movie.id).toList();

    await _userDoc(currentUser.id).update({
      'watchList':
          updatedList.map((e) => MovieModel.fromEntity(e).toJson()).toList(),
    });

    return UserModel.fromEntity(
      currentUser.copyWith(wishListMovies: updatedList),
    );
  }

  @override
  Future<UserModel> addMovieToHistory({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) async {
    final exists = currentUser.watchedMovies.any((m) => m.id == movie.id);
    if (exists) {
      return UserModel.fromEntity(currentUser);
    }

    final updatedList = [...currentUser.watchedMovies, movie];
    await _userDoc(currentUser.id).update({
      'history':
          updatedList.map((e) => MovieModel.fromEntity(e).toJson()).toList(),
    });

    return UserModel.fromEntity(
      currentUser.copyWith(watchedMovies: updatedList),
    );
  }
}
