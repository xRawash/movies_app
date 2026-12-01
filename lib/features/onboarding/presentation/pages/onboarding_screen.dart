import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/assets_manager.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/sources/routes_manager.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/core/widgets/custom_elevated_button.dart';
import 'package:movies_app/features/onboarding/domain/entities/onboarding_entity.dart';
import 'package:movies_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;

  static final List<OnboardingEntity> _pages = [
    OnboardingEntity(
      label: 'Find Your Next Favorite Movie Here',
      description:
          'Get access to a huge library of movies to suit all tastes. You will surely like it.',
      imagePath: ImageAssets.onboarding1,
    ),
    OnboardingEntity(
      label: 'Discover Movies',
      description:
          'Explore a vast collection of movies in all qualities and genres. Find your next favorite film with ease.',
      imagePath: ImageAssets.onboarding2,
    ),
    OnboardingEntity(
      label: 'Explore All Genres',
      description:
          'Discover movies from every genre, in all available qualities. Find something new and exciting to watch every day.',
      imagePath: ImageAssets.onboarding3,
    ),
    OnboardingEntity(
      label: 'Create WatchLists',
      description:
          'Save movies to your watchlist to keep track of what you want to watch next. Enjoy films in various qualities and genres.',
      imagePath: ImageAssets.onboarding4,
    ),
    OnboardingEntity(
      label: 'Rate, Review, and Learn',
      description:
          "Share your thoughts on the movies you've watched. Dive deep into film details and help others discover great movies with your reviews.",
      imagePath: ImageAssets.onboarding5,
    ),
    OnboardingEntity(
      label: 'Start Watching Now',
      description: '',
      imagePath: ImageAssets.onboarding6,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        if (state.status == OnboardingStatus.completed) {
          Navigator.pushReplacementNamed(context, RoutesManager.register);
        } else if (state.status == OnboardingStatus.error &&
            state.errorMessage != null) {
          ToastHelper.showError(state.errorMessage!);
        }
      },
      builder: (context, state) {
        final currentIndex = state.currentIndex;
        final isFirstPage = currentIndex == 0;
        final isLastPage = currentIndex == _pages.length - 1;

        return Scaffold(
          body: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) =>
                    context.read<OnboardingCubit>().onPageChanged(index),
                itemBuilder: (context, index) {
                  return Image.asset(
                    _pages[index].imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  );
                },
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: currentIndex == 0
                        ? Colors.transparent
                        : ColorsManager.black,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _pages[currentIndex].label,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _pages[currentIndex].description,
                        style: currentIndex == 0
                            ? Theme.of(context).textTheme.displayMedium
                            : Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      CustomElevatedButton(
                        title: Text(
                          isFirstPage
                              ? 'Explore Now'
                              : isLastPage
                                  ? 'Finish'
                                  : 'Next',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        onPressed: () {
                          if (isLastPage) {
                            context
                                .read<OnboardingCubit>()
                                .completeOnboarding();
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        backgroundColor: ColorsManager.yellow,
                      ),
                      if (currentIndex > 1) ...[
                        const SizedBox(height: 12),
                        CustomElevatedButton(
                          title: Text(
                            'Back',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          onPressed: () {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          },
                          backgroundColor: ColorsManager.black,
                          borderColor: ColorsManager.yellow,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
