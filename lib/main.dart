import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';
import 'package:movies_app/config/theme_manager.dart';
import 'package:movies_app/core/di/dependency_injection.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/core/sources/api_constants.dart';
import 'package:movies_app/core/sources/routes_manager.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/auth/domain/use_cases/auth_use_cases.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/onboarding/domain/use_cases/onboarding_use_cases.dart';
import 'package:movies_app/features/profile/presentation/cubit/bookmark_cubit.dart';
import 'package:movies_app/l10n/app_localizations.dart';
import 'package:movies_app/providers/config_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await GoogleSignIn.instance.initialize(
    serverClientId: ApiConstants.googleServerClientId,
  );
  await LibtorrentFlutter.init();
  await configureDependencies();

  final isFinishedOnboarding = getIt<CheckOnboardingUseCase>()();
  final userResult = await getIt<GetCurrentUserUseCase>()();
  final UserEntity? initialUser = switch (userResult) {
    Success(:final data) => data,
    ErrorResult() => null,
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ConfigProvider(getIt<SharedPreferences>()),
        ),
        BlocProvider(
          create: (_) => getIt<AuthCubit>()..setInitialUser(initialUser),
        ),
        BlocProvider(
          create: (_) => getIt<BookmarkCubit>(),
        ),
      ],
      child: MoviesApp(
        isFinishedOnboarding: isFinishedOnboarding,
        isLoggedIn: initialUser != null,
      ),
    ),
  );
}

class MoviesApp extends StatelessWidget {
  const MoviesApp({
    super.key,
    required this.isFinishedOnboarding,
    required this.isLoggedIn,
  });

  final bool isFinishedOnboarding;
  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    final configProvider = context.watch<ConfigProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(configProvider.currentLanguage == 'en' ? 'en' : 'ar'),
      initialRoute: !isFinishedOnboarding
          ? RoutesManager.onboarding
          : isLoggedIn
              ? RoutesManager.mainScreen
              : RoutesManager.register,
      onGenerateRoute: RoutesManager.getRoute,
      theme: ThemeManager.light,
      darkTheme: ThemeManager.dark,
      themeMode: ThemeMode.system,
    );
  }
}
