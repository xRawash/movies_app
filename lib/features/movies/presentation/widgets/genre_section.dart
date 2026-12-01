import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/di/dependency_injection.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/genres_ids.dart';
import 'package:movies_app/core/sources/routes_manager.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/presentation/cubit/genre_cubit.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_item.dart';
import 'package:movies_app/l10n/app_localizations.dart';
import 'package:movies_app/providers/config_provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

class GenreSection extends StatelessWidget {
  const GenreSection({super.key, required this.genre});

  final String genre;

  @override
  Widget build(BuildContext context) {
    final title = GenresIds.getLocalizedGenre(context, genre);
    final configProvider = context.watch<ConfigProvider>();

    return BlocProvider(
      create: (_) => getIt<GenreCubit>()..loadMoviesByGenre(genre),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      RoutesManager.moviesByGenre,
                      arguments: {'genreId': genre},
                    );
                  },
                  child: Text(
                    configProvider.currentLanguage == 'en'
                        ? '${AppLocalizations.of(context)!.seeMore}  →'
                        : '${AppLocalizations.of(context)!.seeMore}  ←',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: ColorsManager.yellow,
                          fontSize: 14,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 240,
            child: BlocBuilder<GenreCubit, GenreState>(
              builder: (context, state) {
                if (state.status == GenreStatus.error && state.movies.isEmpty) {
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
                              .read<GenreCubit>()
                              .loadMoviesByGenre(genre),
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
                    ? state.movies.take(6).toList()
                    : List.generate(
                        6,
                        (index) => MovieEntity(
                          id: index,
                          title: 'Loading Movie',
                          year: 2024,
                        ),
                      );

                return Skeletonizer(
                  enabled: state.isLoading,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: movies.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      return Container(
                        width: 140,
                        margin: const EdgeInsets.only(right: 12),
                        child: MovieItem(movie: movies[index]),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
