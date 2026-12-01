import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/genres_ids.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/features/main_layout/presentation/widgets/custom_tab_bar.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/presentation/cubit/discover_cubit.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_item.dart';
import 'package:skeletonizer/skeletonizer.dart';

class DiscoverTab extends StatelessWidget {
  const DiscoverTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<DiscoverCubit, DiscoverState>(
        builder: (context, state) {
          return Column(
            children: [
              const SizedBox(height: 16),
              CustomTabBar(
                genres: GenresIds.genres,
                selectedGenre: state.selectedGenre,
                selectedBgColor: ColorsManager.yellow,
                unselectedBgColor: Colors.transparent,
                selectedFgColor: ColorsManager.black,
                unSelectedFgColor: ColorsManager.yellow,
                onSelectedGenreChanged: (genre) {
                  if (genre == state.selectedGenre) return;
                  context.read<DiscoverCubit>().loadMoviesByGenre(genre);
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (state.status == DiscoverStatus.error &&
                        state.movies.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Error loading movies',
                              style: TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            CustomElevatedButton(
                              title: const Text(
                                'Try Again',
                                style: TextStyle(color: Colors.black),
                              ),
                              onPressed: () => context
                                  .read<DiscoverCubit>()
                                  .loadMoviesByGenre(state.selectedGenre),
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
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: movies.length,
                        itemBuilder: (context, index) =>
                            MovieItem(movie: movies[index]),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
