import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/assets_manager.dart';
import 'package:movies_app/core/sources/avatar_seeds.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/routes_manager.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:movies_app/features/movies/presentation/widgets/movie_item.dart';
import 'package:movies_app/features/profile/presentation/cubit/profile_tab_cubit.dart';
import 'package:movies_app/l10n/app_localizations.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.feedbackId != current.feedbackId,
      listener: (context, state) {
        if (state.status == AuthStatus.error && state.errorMessage != null) {
          ToastHelper.showError(state.errorMessage!);
        } else if (state.status == AuthStatus.unauthenticated) {
          ToastHelper.showSuccess(l10n.loggedOutSuccessfully);
          Navigator.pushReplacementNamed(context, RoutesManager.login);
        }
      },
      builder: (context, authState) {
        final user = authState.user;
        final wishList = user?.wishListMovies ?? const [];
        final history = user?.watchedMovies ?? const [];

        return BlocBuilder<ProfileTabCubit, int>(
          builder: (context, selectedTab) {
            final movies = selectedTab == 0 ? wishList : history;

            return SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.only(
                        top: 50,
                        left: 16,
                        right: 16,
                        bottom: 16,
                      ),
                      color: ColorsManager.darkGrey,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 100,
                                      height: 100,
                                      child: CircleAvatar(
                                        child: Image.network(
                                          AvatarSeeds.getAvatarUrl(
                                            user?.avatarName,
                                          ),
                                          errorBuilder: (_, _, _) =>
                                              const Icon(Icons.broken_image),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      user?.name ?? '',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineLarge,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      wishList.length.toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge!
                                          .copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      l10n.wishList,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      history.length.toString(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge!
                                          .copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      l10n.history,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 23),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: CustomElevatedButton(
                                  title: Text(
                                    l10n.editProfile,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium!
                                        .copyWith(
                                          fontWeight: FontWeight.normal,
                                        ),
                                  ),
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      RoutesManager.updateProfile,
                                    );
                                  },
                                  backgroundColor: ColorsManager.yellow,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 1,
                                child: CustomElevatedButton(
                                  title: authState.isLoading
                                      ? const CircularProgressIndicator()
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                l10n.exit,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium,
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 2,
                                              ),
                                            ),
                                            const Icon(
                                              Icons.logout,
                                              color: Colors.white,
                                            ),
                                          ],
                                        ),
                                  onPressed: authState.isLoading
                                      ? null
                                      : () =>
                                          context.read<AuthCubit>().signOut(),
                                  backgroundColor: ColorsManager.red,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          DefaultTabController(
                            initialIndex: selectedTab,
                            length: 2,
                            child: TabBar(
                              onTap: (index) => context
                                  .read<ProfileTabCubit>()
                                  .changeTab(index),
                              indicatorSize: TabBarIndicatorSize.tab,
                              unselectedLabelStyle:
                                  Theme.of(context).textTheme.bodyMedium,
                              labelStyle:
                                  Theme.of(context).textTheme.bodyMedium,
                              indicatorColor: ColorsManager.yellow,
                              tabs: [
                                Tab(
                                  text: l10n.wishList,
                                  icon: const Icon(
                                    Icons.list,
                                    color: ColorsManager.yellow,
                                  ),
                                ),
                                Tab(
                                  text: l10n.history,
                                  icon: const Icon(
                                    Icons.folder,
                                    color: ColorsManager.yellow,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: movies.isEmpty
                          ? Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 40.0),
                              child: Image.asset(ImageAssets.empty),
                            )
                          : GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 0.7,
                              ),
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: movies.length,
                              itemBuilder: (context, index) =>
                                  MovieItem(movie: movies[index]),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
