import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/profile/domain/use_cases/profile_use_cases.dart';

enum BookmarkStatus { initial, updating, success, error }

class BookmarkState extends Equatable {
  final BookmarkStatus status;
  final UserEntity? updatedUser;
  final String? successMessage;
  final String? errorMessage;
  final int feedbackId;

  const BookmarkState({
    this.status = BookmarkStatus.initial,
    this.updatedUser,
    this.successMessage,
    this.errorMessage,
    this.feedbackId = 0,
  });

  bool get isUpdating => status == BookmarkStatus.updating;

  BookmarkState copyWith({
    BookmarkStatus? status,
    UserEntity? updatedUser,
    String? successMessage,
    String? errorMessage,
    int? feedbackId,
  }) {
    return BookmarkState(
      status: status ?? this.status,
      updatedUser: updatedUser ?? this.updatedUser,
      successMessage: successMessage,
      errorMessage: errorMessage,
      feedbackId: feedbackId ?? this.feedbackId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        updatedUser,
        successMessage,
        errorMessage,
        feedbackId,
      ];
}

@injectable
class BookmarkCubit extends Cubit<BookmarkState> {
  final AddMovieToWishListUseCase _addMovieToWishListUseCase;
  final RemoveMovieFromWishListUseCase _removeMovieFromWishListUseCase;

  BookmarkCubit(
    this._addMovieToWishListUseCase,
    this._removeMovieFromWishListUseCase,
  ) : super(const BookmarkState());

  Future<void> toggleBookmark({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) async {
    if (state.isUpdating || movie.id == 0) return;

    emit(state.copyWith(status: BookmarkStatus.updating));

    final isBookmarked =
        currentUser.wishListMovies.any((item) => item.id == movie.id);

    final result = isBookmarked
        ? await _removeMovieFromWishListUseCase(
            currentUser: currentUser,
            movie: movie,
          )
        : await _addMovieToWishListUseCase(
            currentUser: currentUser,
            movie: movie,
          );

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: BookmarkStatus.success,
          updatedUser: data,
          successMessage: isBookmarked
              ? 'Movie removed from wishlist'
              : 'Movie added to wishlist',
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: BookmarkStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }
}
