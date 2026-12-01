import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/di/dependency_injection.dart';
import 'package:movies_app/features/auth/presentation/pages/forget_password_screen.dart';
import 'package:movies_app/features/auth/presentation/pages/login_screen.dart';
import 'package:movies_app/features/auth/presentation/pages/register_screen.dart';
import 'package:movies_app/features/main_layout/presentation/pages/main_layout_screen.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/presentation/cubit/genre_cubit.dart';
import 'package:movies_app/features/movies/presentation/cubit/movie_detail_cubit.dart';
import 'package:movies_app/features/movies/presentation/pages/movie_details_screen.dart';
import 'package:movies_app/features/movies/presentation/pages/movies_by_genres_screen.dart';
import 'package:movies_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:movies_app/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:movies_app/features/profile/presentation/cubit/update_profile_cubit.dart';
import 'package:movies_app/features/profile/presentation/pages/update_profile_screen.dart';
import 'package:movies_app/features/torrent_player/presentation/cubit/subtitle_cubit.dart';
import 'package:movies_app/features/torrent_player/presentation/cubit/torrent_player_cubit.dart';
import 'package:movies_app/features/torrent_player/presentation/pages/torrent_player_screen.dart';
import 'package:page_transition/page_transition.dart';

class RoutesManager {
  static const String onboarding = '/onboarding';
  static const String register = '/register';
  static const String login = '/login';
  static const String forgetPassword = '/forgetPassword';
  static const String mainScreen = '/mainScreen';
  static const String updateProfile = '/updateProfile';
  static const String movieDetails = '/movieDetails';
  static const String torrentPlayer = '/torrentPlayer';
  static const String moviesByGenre = '/moviesByGenre';

  static Route<dynamic>? getRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return _buildRoute(
          settings,
          BlocProvider(
            create: (_) => getIt<OnboardingCubit>(),
            child: const OnboardingScreen(),
          ),
        );

      case register:
        return _buildRoute(settings, const RegisterScreen());

      case login:
        return _buildRoute(settings, const LoginScreen());

      case forgetPassword:
        return _buildRoute(settings, const ForgetPasswordScreen());

      case mainScreen:
        return _buildRoute(settings, const MainLayoutScreen());

      case updateProfile:
        return _buildRoute(
          settings,
          BlocProvider(
            create: (_) => getIt<UpdateProfileCubit>(),
            child: const UpdateProfileScreen(),
          ),
        );

      case movieDetails:
        final movie = settings.arguments;
        if (movie is! MovieEntity) return null;
        return _buildRoute(
          settings,
          BlocProvider(
            create: (_) =>
                getIt<MovieDetailCubit>()..getMovieDetails(movie.id),
            child: MovieDetailsScreen(initialMovie: movie),
          ),
        );

      case torrentPlayer:
        final args = settings.arguments;
        if (args is! Map<String, dynamic>) return null;

        final magnetLink = args['magnetLink'];
        final torrentId = args['torrentId'];
        final movie = args['movie'];

        if (magnetLink is! String ||
            magnetLink.isEmpty ||
            torrentId is! String ||
            torrentId.isEmpty ||
            movie is! MovieEntity) {
          return null;
        }

        return _buildRoute(
          settings,
          MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<TorrentPlayerCubit>()),
              BlocProvider(create: (_) => getIt<SubtitleCubit>()),
            ],
            child: TorrentPlayerScreen(
              magnetLink: magnetLink,
              torrentId: torrentId,
              movie: movie,
            ),
          ),
        );

      case moviesByGenre:
        final args = settings.arguments as Map<String, dynamic>?;
        final genreId = args?['genreId'] as String? ?? '';
        return _buildRoute(
          settings,
          BlocProvider(
            create: (_) => getIt<GenreCubit>()..loadMoviesByGenre(genreId),
            child: MoviesByGenresScreen(genreId: genreId),
          ),
        );

      default:
        return null;
    }
  }

  static PageTransition<dynamic> _buildRoute(
    RouteSettings settings,
    Widget page,
  ) {
    return PageTransition(
      type: PageTransitionType.fade,
      duration: const Duration(milliseconds: 300),
      child: page,
      settings: settings,
    );
  }
}
