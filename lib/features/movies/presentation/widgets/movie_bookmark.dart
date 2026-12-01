import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/profile/presentation/cubit/bookmark_cubit.dart';

class MovieBookmark extends StatelessWidget {
  const MovieBookmark({super.key, required this.movie});

  final MovieEntity movie;

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthCubit>().state.user;
    final isBookmarked =
        currentUser?.wishListMovies.any((item) => item.id == movie.id) ?? false;

    return BlocConsumer<BookmarkCubit, BookmarkState>(
      listenWhen: (previous, current) =>
          previous.feedbackId != current.feedbackId,
      listener: (context, state) {
        if (state.status == BookmarkStatus.success) {
          if (state.updatedUser != null) {
            context.read<AuthCubit>().updateUser(state.updatedUser!);
          }
          if (state.successMessage != null) {
            ToastHelper.showSuccess(state.successMessage!);
          }
        } else if (state.status == BookmarkStatus.error &&
            state.errorMessage != null) {
          ToastHelper.showError(state.errorMessage!);
        }
      },
      builder: (context, state) {
        return IconButton(
          onPressed: movie.id == 0 || currentUser == null || state.isUpdating
              ? null
              : () => context.read<BookmarkCubit>().toggleBookmark(
                    currentUser: currentUser,
                    movie: movie,
                  ),
          icon: Icon(
            isBookmarked ? Icons.bookmark : Icons.bookmark_outline_sharp,
          ),
          color: Colors.white,
        );
      },
    );
  }
}
