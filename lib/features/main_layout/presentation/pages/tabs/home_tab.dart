import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/assets_manager.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/genres_ids.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/presentation/cubit/home_cubit.dart';
import 'package:movies_app/features/movies/presentation/widgets/genre_section.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_item.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final PageController _pageController;
  double _currentPage = 0.0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.55, initialPage: 0);
    _pageController.addListener(() {
      if (mounted) {
        setState(() {
          _currentPage = _pageController.page ?? 0.0;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
      listener: (context, state) {
        if (state.status == HomeStatus.error && state.errorMessage != null) {
          ToastHelper.showError(state.errorMessage!);
        }
      },
      builder: (context, state) {
        if (state.status == HomeStatus.error && state.movies.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Error loading movies',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 12),
                CustomElevatedButton(
                  title: Text(
                    'Try Again',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  onPressed: () => context.read<HomeCubit>().loadMovies(),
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

        final currentIndex = _currentPage.round().clamp(0, movies.length - 1);
        final currentBg = movies.isNotEmpty
            ? (movies[currentIndex].backgroundImage ??
                movies[currentIndex].mediumCoverImage)
            : null;

        return Skeletonizer(
          enabled: state.isLoading,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 580,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (currentBg != null && currentBg.isNotEmpty)
                        Image.network(
                          currentBg,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Container(color: Colors.black),
                        ),
                      BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                        child: Container(
                          color: Colors.black.withValues(alpha: 0.6),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 12),
                          Image.asset(ImageAssets.availableNow, height: 35),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 380,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: movies.length,
                              allowImplicitScrolling: true,
                              itemBuilder: (context, index) {
                                final value =
                                    (1 - (_currentPage - index).abs() * 0.3)
                                        .clamp(0.7, 1.0);
                                return Center(
                                  child: Transform.scale(
                                    scale: value,
                                    child: MovieItem(movie: movies[index]),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          Image.asset(ImageAssets.watchNow, height: 35),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ...GenresIds.genres
                    .take(5)
                    .map((genre) => GenreSection(genre: genre)),
              ],
            ),
          ),
        );
      },
    );
  }
}
