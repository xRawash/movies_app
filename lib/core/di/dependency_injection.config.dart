// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;
import 'package:libtorrent_flutter/libtorrent_flutter.dart' as _i547;
import 'package:movies_app/core/di/register_module.dart' as _i114;
import 'package:movies_app/features/auth/data/data_sources/auth_remote_data_source.dart'
    as _i510;
import 'package:movies_app/features/auth/data/repositories/auth_repository_impl.dart'
    as _i95;
import 'package:movies_app/features/auth/domain/repositories/auth_repository.dart'
    as _i88;
import 'package:movies_app/features/auth/domain/use_cases/auth_use_cases.dart'
    as _i51;
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart'
    as _i489;
import 'package:movies_app/features/movies/data/data_sources/movie_remote_data_source.dart'
    as _i1004;
import 'package:movies_app/features/movies/data/repositories/movie_repository_impl.dart'
    as _i980;
import 'package:movies_app/features/movies/domain/repositories/movie_repository.dart'
    as _i544;
import 'package:movies_app/features/movies/domain/use_cases/movie_use_cases.dart'
    as _i499;
import 'package:movies_app/features/movies/presentation/cubit/discover_cubit.dart'
    as _i827;
import 'package:movies_app/features/movies/presentation/cubit/genre_cubit.dart'
    as _i288;
import 'package:movies_app/features/movies/presentation/cubit/home_cubit.dart'
    as _i421;
import 'package:movies_app/features/movies/presentation/cubit/movie_detail_cubit.dart'
    as _i579;
import 'package:movies_app/features/movies/presentation/cubit/search_cubit.dart'
    as _i309;
import 'package:movies_app/features/onboarding/data/data_sources/onboarding_local_data_source.dart'
    as _i1060;
import 'package:movies_app/features/onboarding/data/repositories/onboarding_repository_impl.dart'
    as _i473;
import 'package:movies_app/features/onboarding/domain/repositories/onboarding_repository.dart'
    as _i131;
import 'package:movies_app/features/onboarding/domain/use_cases/onboarding_use_cases.dart'
    as _i957;
import 'package:movies_app/features/onboarding/presentation/cubit/onboarding_cubit.dart'
    as _i168;
import 'package:movies_app/features/profile/data/data_sources/profile_remote_data_source.dart'
    as _i1047;
import 'package:movies_app/features/profile/data/repositories/profile_repository_impl.dart'
    as _i263;
import 'package:movies_app/features/profile/domain/repositories/profile_repository.dart'
    as _i625;
import 'package:movies_app/features/profile/domain/use_cases/profile_use_cases.dart'
    as _i643;
import 'package:movies_app/features/profile/presentation/cubit/bookmark_cubit.dart'
    as _i616;
import 'package:movies_app/features/profile/presentation/cubit/profile_tab_cubit.dart'
    as _i466;
import 'package:movies_app/features/profile/presentation/cubit/update_profile_cubit.dart'
    as _i811;
import 'package:movies_app/features/torrent_player/data/data_sources/playback_progress_local_data_source.dart'
    as _i849;
import 'package:movies_app/features/torrent_player/data/data_sources/subtitle_remote_data_source.dart'
    as _i882;
import 'package:movies_app/features/torrent_player/data/repositories/playback_progress_repository_impl.dart'
    as _i366;
import 'package:movies_app/features/torrent_player/data/repositories/subtitle_repository_impl.dart'
    as _i404;
import 'package:movies_app/features/torrent_player/domain/repositories/playback_progress_repository.dart'
    as _i779;
import 'package:movies_app/features/torrent_player/domain/repositories/subtitle_repository.dart'
    as _i982;
import 'package:movies_app/features/torrent_player/domain/use_cases/torrent_player_use_cases.dart'
    as _i680;
import 'package:movies_app/features/torrent_player/presentation/cubit/subtitle_cubit.dart'
    as _i498;
import 'package:movies_app/features/torrent_player/presentation/cubit/torrent_player_cubit.dart'
    as _i546;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    gh.factory<_i466.ProfileTabCubit>(() => _i466.ProfileTabCubit());
    gh.lazySingleton<_i59.FirebaseAuth>(() => registerModule.firebaseAuth);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => registerModule.firestore);
    gh.lazySingleton<_i116.GoogleSignIn>(() => registerModule.googleSignIn);
    gh.lazySingleton<_i519.Client>(() => registerModule.httpClient);
    gh.lazySingleton<_i547.LibtorrentFlutter>(() => registerModule.libtorrent);
    gh.lazySingleton<_i510.AuthRemoteDataSource>(
      () => _i510.AuthRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i116.GoogleSignIn>(),
      ),
    );
    gh.lazySingleton<_i1047.ProfileRemoteDataSource>(
      () => _i1047.ProfileRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i116.GoogleSignIn>(),
      ),
    );
    gh.lazySingleton<_i88.AuthRepository>(
      () => _i95.AuthRepositoryImpl(gh<_i510.AuthRemoteDataSource>()),
    );
    gh.lazySingleton<_i849.PlaybackProgressLocalDataSource>(
      () => _i849.PlaybackProgressLocalDataSourceImpl(
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i882.SubtitleRemoteDataSource>(
      () => _i882.SubtitleRemoteDataSourceImpl(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i1060.OnboardingLocalDataSource>(
      () => _i1060.OnboardingLocalDataSourceImpl(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i51.GetCurrentUserUseCase>(
      () => _i51.GetCurrentUserUseCase(gh<_i88.AuthRepository>()),
    );
    gh.factory<_i51.LoginUseCase>(
      () => _i51.LoginUseCase(gh<_i88.AuthRepository>()),
    );
    gh.factory<_i51.RegisterUseCase>(
      () => _i51.RegisterUseCase(gh<_i88.AuthRepository>()),
    );
    gh.factory<_i51.LoginWithGoogleUseCase>(
      () => _i51.LoginWithGoogleUseCase(gh<_i88.AuthRepository>()),
    );
    gh.factory<_i51.SignUpWithGoogleUseCase>(
      () => _i51.SignUpWithGoogleUseCase(gh<_i88.AuthRepository>()),
    );
    gh.factory<_i51.ResetPasswordUseCase>(
      () => _i51.ResetPasswordUseCase(gh<_i88.AuthRepository>()),
    );
    gh.factory<_i51.SignOutUseCase>(
      () => _i51.SignOutUseCase(gh<_i88.AuthRepository>()),
    );
    gh.lazySingleton<_i1004.MovieRemoteDataSource>(
      () => _i1004.MovieRemoteDataSourceImpl(gh<_i519.Client>()),
    );
    gh.factory<_i489.AuthCubit>(
      () => _i489.AuthCubit(
        gh<_i51.GetCurrentUserUseCase>(),
        gh<_i51.LoginUseCase>(),
        gh<_i51.RegisterUseCase>(),
        gh<_i51.LoginWithGoogleUseCase>(),
        gh<_i51.SignUpWithGoogleUseCase>(),
        gh<_i51.ResetPasswordUseCase>(),
        gh<_i51.SignOutUseCase>(),
      ),
    );
    gh.lazySingleton<_i625.ProfileRepository>(
      () => _i263.ProfileRepositoryImpl(gh<_i1047.ProfileRemoteDataSource>()),
    );
    gh.lazySingleton<_i982.SubtitleRepository>(
      () => _i404.SubtitleRepositoryImpl(gh<_i882.SubtitleRemoteDataSource>()),
    );
    gh.lazySingleton<_i544.MovieRepository>(
      () => _i980.MovieRepositoryImpl(gh<_i1004.MovieRemoteDataSource>()),
    );
    gh.lazySingleton<_i131.OnboardingRepository>(
      () => _i473.OnboardingRepositoryImpl(
        gh<_i1060.OnboardingLocalDataSource>(),
      ),
    );
    gh.factory<_i680.SearchSubtitlesUseCase>(
      () => _i680.SearchSubtitlesUseCase(gh<_i982.SubtitleRepository>()),
    );
    gh.factory<_i680.DownloadSubtitleUseCase>(
      () => _i680.DownloadSubtitleUseCase(gh<_i982.SubtitleRepository>()),
    );
    gh.factory<_i499.GetHomeMoviesUseCase>(
      () => _i499.GetHomeMoviesUseCase(gh<_i544.MovieRepository>()),
    );
    gh.factory<_i499.GetMoviesByGenreUseCase>(
      () => _i499.GetMoviesByGenreUseCase(gh<_i544.MovieRepository>()),
    );
    gh.factory<_i499.SearchMoviesUseCase>(
      () => _i499.SearchMoviesUseCase(gh<_i544.MovieRepository>()),
    );
    gh.factory<_i499.GetMovieDetailsUseCase>(
      () => _i499.GetMovieDetailsUseCase(gh<_i544.MovieRepository>()),
    );
    gh.lazySingleton<_i779.PlaybackProgressRepository>(
      () => _i366.PlaybackProgressRepositoryImpl(
        gh<_i849.PlaybackProgressLocalDataSource>(),
      ),
    );
    gh.factory<_i309.SearchCubit>(
      () => _i309.SearchCubit(gh<_i499.SearchMoviesUseCase>()),
    );
    gh.factory<_i680.GetMoviePlaybackProgressUseCase>(
      () => _i680.GetMoviePlaybackProgressUseCase(
        gh<_i779.PlaybackProgressRepository>(),
      ),
    );
    gh.factory<_i579.MovieDetailCubit>(
      () => _i579.MovieDetailCubit(
        gh<_i499.GetMovieDetailsUseCase>(),
        gh<_i680.GetMoviePlaybackProgressUseCase>(),
      ),
    );
    gh.factory<_i421.HomeCubit>(
      () => _i421.HomeCubit(gh<_i499.GetHomeMoviesUseCase>()),
    );
    gh.factory<_i827.DiscoverCubit>(
      () => _i827.DiscoverCubit(gh<_i499.GetMoviesByGenreUseCase>()),
    );
    gh.factory<_i288.GenreCubit>(
      () => _i288.GenreCubit(gh<_i499.GetMoviesByGenreUseCase>()),
    );
    gh.factory<_i643.UpdateProfileUseCase>(
      () => _i643.UpdateProfileUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i643.DeleteAccountUseCase>(
      () => _i643.DeleteAccountUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i643.AddMovieToWishListUseCase>(
      () => _i643.AddMovieToWishListUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i643.RemoveMovieFromWishListUseCase>(
      () => _i643.RemoveMovieFromWishListUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i643.AddMovieToHistoryUseCase>(
      () => _i643.AddMovieToHistoryUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i957.CompleteOnboardingUseCase>(
      () => _i957.CompleteOnboardingUseCase(gh<_i131.OnboardingRepository>()),
    );
    gh.factory<_i957.CheckOnboardingUseCase>(
      () => _i957.CheckOnboardingUseCase(gh<_i131.OnboardingRepository>()),
    );
    gh.factory<_i498.SubtitleCubit>(
      () => _i498.SubtitleCubit(
        gh<_i680.SearchSubtitlesUseCase>(),
        gh<_i680.DownloadSubtitleUseCase>(),
      ),
    );
    gh.factory<_i616.BookmarkCubit>(
      () => _i616.BookmarkCubit(
        gh<_i643.AddMovieToWishListUseCase>(),
        gh<_i643.RemoveMovieFromWishListUseCase>(),
      ),
    );
    gh.factory<_i168.OnboardingCubit>(
      () => _i168.OnboardingCubit(gh<_i957.CompleteOnboardingUseCase>()),
    );
    gh.factory<_i680.GetResumePositionUseCase>(
      () => _i680.GetResumePositionUseCase(
        gh<_i779.PlaybackProgressRepository>(),
      ),
    );
    gh.factory<_i680.SaveResumePositionUseCase>(
      () => _i680.SaveResumePositionUseCase(
        gh<_i779.PlaybackProgressRepository>(),
      ),
    );
    gh.factory<_i811.UpdateProfileCubit>(
      () => _i811.UpdateProfileCubit(
        gh<_i643.UpdateProfileUseCase>(),
        gh<_i643.DeleteAccountUseCase>(),
      ),
    );
    gh.factory<_i546.TorrentPlayerCubit>(
      () => _i546.TorrentPlayerCubit(
        gh<_i547.LibtorrentFlutter>(),
        gh<_i680.GetResumePositionUseCase>(),
        gh<_i680.SaveResumePositionUseCase>(),
        gh<_i643.AddMovieToHistoryUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i114.RegisterModule {}
