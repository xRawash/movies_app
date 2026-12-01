import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/genres_ids.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/core/widgets/custom_card.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/presentation/cubit/movie_detail_cubit.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_bookmark.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_item.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_progress_tracker.dart';
import 'package:movies_app/features/movies/presentation/widgets/resolution_dialog.dart';
import 'package:movies_app/l10n/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';

class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({super.key, required this.initialMovie});

  final MovieEntity initialMovie;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<MovieDetailCubit, MovieDetailState>(
      listener: (context, state) {
        if (state.status == MovieDetailStatus.error &&
            state.errorMessage != null) {
          ToastHelper.showError(state.errorMessage!);
        }
      },
      builder: (context, state) {
        if (state.status == MovieDetailStatus.error && state.movie == null) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new),
                color: Colors.white,
              ),
            ),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Error loading movie details',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  CustomElevatedButton(
                    title: const Text(
                      'Try Again',
                      style: TextStyle(color: Colors.black),
                    ),
                    onPressed: () => context
                        .read<MovieDetailCubit>()
                        .getMovieDetails(initialMovie.id),
                    backgroundColor: ColorsManager.yellow,
                  ),
                ],
              ),
            ),
          );
        }

        if (!state.isLoading && state.movie == null) {
          return const Scaffold(
            body: Center(
              child: Text(
                'No movie details found',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final detailedMovie = state.movie ??
            initialMovie.copyWith(
              descriptionFull: 'Loading movie description...',
              genres: const ['Action', 'Drama'],
            );

        final currentUser = context.watch<AuthCubit>().state.user;
        final isInHistory = currentUser?.watchedMovies
                .any((m) => m.id == detailedMovie.id) ??
            false;
        final playbackProgress = state.playbackProgress;
        final showContinue = isInHistory &&
            playbackProgress != null &&
            playbackProgress.isUnfinished;

        Future<void> onWatchPressed() async {
          await showResolutionDialog(context, detailedMovie);
          if (context.mounted) {
            context
                .read<MovieDetailCubit>()
                .refreshPlaybackProgress(detailedMovie.id);
          }
        }

        return Skeletonizer(
          enabled: state.isLoading,
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new),
                color: Colors.white,
              ),
              actions: [MovieBookmark(movie: detailedMovie)],
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      if ((detailedMovie.largeCoverImage ?? '').isNotEmpty)
                        Image(
                          image: NetworkImage(detailedMovie.largeCoverImage!),
                          opacity: const AlwaysStoppedAnimation(0.3),
                          errorBuilder: (_, _, _) => const SizedBox(
                            height: 300,
                            width: double.infinity,
                          ),
                        )
                      else
                        const SizedBox(height: 300, width: double.infinity),
                      Column(
                        children: [
                          IconButton(
                            onPressed: onWatchPressed,
                            icon: const Icon(Icons.play_circle_filled_sharp),
                            color: ColorsManager.yellow,
                            iconSize: 100,
                          ),
                          Text(
                            detailedMovie.title,
                            style: Theme.of(context).textTheme.labelMedium,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            detailedMovie.year.toString(),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      spacing: 16,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showContinue)
                          MovieProgressTracker(
                            progress: playbackProgress,
                            runtimeMinutes: detailedMovie.runtime,
                          ),
                        CustomElevatedButton(
                          title: Text(
                            showContinue ? l10n.continueWatching : l10n.watch,
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          onPressed: onWatchPressed,
                          backgroundColor: ColorsManager.red,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: CustomCard(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.favorite,
                                      color: ColorsManager.yellow,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        detailedMovie.likeCount.toString(),
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall
                                            ?.copyWith(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CustomCard(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.access_time_filled_sharp,
                                      color: ColorsManager.yellow,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        detailedMovie.runtime.toString(),
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall
                                            ?.copyWith(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CustomCard(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: ColorsManager.yellow,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        detailedMovie.rating.toString(),
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall
                                            ?.copyWith(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          l10n.screenshots,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        ListView.separated(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) => ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: detailedMovie
                                    .mediumScreenshotImages.isNotEmpty
                                ? Image.network(
                                    detailedMovie.mediumScreenshotImages[index],
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const Icon(Icons.image),
                                  )
                                : const Icon(Icons.image),
                          ),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemCount:
                              detailedMovie.mediumScreenshotImages.isNotEmpty
                                  ? detailedMovie.mediumScreenshotImages.length
                                  : 2,
                        ),
                        Text(
                          l10n.similar,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.65,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemBuilder: (context, index) => MovieItem(
                            movie: detailedMovie.similarMovies[index],
                          ),
                          itemCount: detailedMovie.similarMovies.length,
                        ),
                        Text(
                          l10n.summary,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        Text(
                          detailedMovie.descriptionFull,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        Text(
                          l10n.cast,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemBuilder: (context, index) {
                            final hasCast = detailedMovie.cast.isNotEmpty;
                            final member =
                                hasCast ? detailedMovie.cast[index] : null;
                            return CustomCard(
                              child: Row(
                                spacing: 15,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.network(
                                      member?.imageUrl ?? '',
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 60,
                                        height: 60,
                                        color: ColorsManager.darkGrey,
                                        child: const Icon(
                                          Icons.person,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Name : ${member?.name ?? 'Loading Name'}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .displaySmall
                                              ?.copyWith(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Character : ${member?.characterName ?? 'Loading Character'}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .displaySmall
                                              ?.copyWith(
                                                fontSize: 13,
                                                color: Colors.white70,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemCount: detailedMovie.cast.isNotEmpty
                              ? detailedMovie.cast.length
                              : 3,
                        ),
                        Text(
                          l10n.genres,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: (detailedMovie.genres.isNotEmpty
                                  ? detailedMovie.genres
                                  : const ['Action', 'Drama', 'Sci-Fi'])
                              .map(
                                (genre) => CustomCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    GenresIds.getLocalizedGenre(context, genre),
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
