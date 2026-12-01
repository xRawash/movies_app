import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/genres_ids.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/presentation/cubit/genre_cubit.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_item.dart';
import 'package:skeletonizer/skeletonizer.dart';

class MoviesByGenresScreen extends StatelessWidget {
  const MoviesByGenresScreen({super.key, required this.genreId});

  final String genreId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(GenresIds.getLocalizedGenre(context, genreId)),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
          color: Colors.white,
        ),
      ),
      body: BlocBuilder<GenreCubit, GenreState>(
        builder: (context, state) {
          if (state.status == GenreStatus.error && state.movies.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.errorMessage ?? 'Error loading movies',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  CustomElevatedButton(
                    title: const Text(
                      'Try Again',
                      style: TextStyle(color: Colors.black),
                    ),
                    onPressed: () =>
                        context.read<GenreCubit>().loadMoviesByGenre(genreId),
                    backgroundColor: ColorsManager.yellow,
                  ),
                ],
              ),
            );
          }

          if (!state.isLoading && state.movies.isEmpty) {
            return const Center(
              child: Text(
                'No movies found',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final movies = state.movies.isNotEmpty
              ? state.movies
              : List.generate(
                  10,
                  (index) => MovieEntity(
                    id: index,
                    title: 'Loading Movie',
                    year: 2024,
                  ),
                );

          return Skeletonizer(
            enabled: state.isLoading,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: movies.length,
              itemBuilder: (context, index) => MovieItem(movie: movies[index]),
            ),
          );
        },
      ),
    );
  }
}
