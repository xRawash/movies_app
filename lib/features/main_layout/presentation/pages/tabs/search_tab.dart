import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/core/widgets/custom_text_field.dart';
import 'package:movies_app/features/movies/presentation/cubit/search_cubit.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_item.dart';
import 'package:movies_app/l10n/app_localizations.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CustomTextField(
              controller: _searchController,
              hint: l10n.search,
              prefixIcon: const Icon(Icons.search),
              onChanged: (value) =>
                  context.read<SearchCubit>().searchMovies(value),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) {
                  if (state.query.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.searchForFavoriteMovies,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  if (state.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: ColorsManager.yellow,
                      ),
                    );
                  }

                  if (state.status == SearchStatus.error &&
                      state.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          CustomElevatedButton(
                            title: const Text(
                              'Try Again',
                              style: TextStyle(color: Colors.black),
                            ),
                            onPressed: () => context
                                .read<SearchCubit>()
                                .searchMovies(_searchController.text),
                            backgroundColor: ColorsManager.yellow,
                          ),
                        ],
                      ),
                    );
                  }

                  if (state.movies.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noMoviesFound,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: state.movies.length,
                    itemBuilder: (context, index) =>
                        MovieItem(movie: state.movies[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
