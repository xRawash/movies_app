# Movies App

A Flutter movie streaming and discovery application built with **Feature-First Clean Architecture**, `flutter_bloc` (Cubits), `get_it` + `injectable` dependency injection, Firebase, and torrent-based video streaming.

## Features

- **Authentication**: Email/password registration, sign-in, password reset, and Google Sign-In powered by Firebase Auth & Cloud Firestore.
- **Localization**: Full English (`en`) and Arabic (`ar`) language support with live switching.
- **Browse & Discover**: Featured carousel on the Home screen, genre-based carousels, full Discover tab by category, and debounced Search.
- **Movie Details**: High-resolution artwork, ratings, runtime, screenshots, cast, genres, and similar movie recommendations.
- **Wishlist & Watch History**: Save/remove movies to/from your wishlist and automatically record movies to your watch history when playback starts.
- **Video Progress Tracker & Resume Playback**: Automatically saves playback position per movie/torrent, displays a progress tracker (`Stopped at` timestamp, duration, percentage bar) on the movie details screen, switches **Watch** to **Continue** for unfinished movies in history, and resumes playback right where you left off.
- **Torrent Video Player & Subtitles**: Choose between available resolutions (`2160p`, `1080p`, `720p`), stream directly via `libtorrent_flutter` + `video_player` + `chewie`, and search/download/apply SRT subtitles via SubDL.
- **Profile Management**: Update display name, phone number, and DiceBear avatar, change language, reset password, or delete account.

## Architecture

This project follows **Feature-First Clean Architecture**:

- **Domain Layer (`domain/`)**: Pure Dart `Equatable` entities, abstract repository contracts returning Dart 3 sealed `Result<T>` (`Success<T>` / `ErrorResult<T>`), and single-responsibility `@injectable` use cases.
- **Data Layer (`data/`)**: Data models extending domain entities (`fromJson` / `toJson` / `fromEntity`), `@LazySingleton` remote/local data sources, and repository implementations mapping SDK/network errors into typed `Failure` classes.
- **Presentation Layer (`presentation/`)**: `@injectable` Cubits with `Equatable` states and declarative `BlocBuilder` / `BlocListener` / `BlocConsumer` screens.
- **Dependency Injection (`lib/core/di/`)**: Configured with `get_it` and `injectable`.

### Project Structure

```text
lib/
├── config/
│   └── theme_manager.dart
├── core/
│   ├── di/                        # GetIt + Injectable setup & generated config
│   ├── errors/                    # Failure hierarchy & Dart 3 sealed Result<T>
│   ├── sources/                   # Assets, colors, routes, API constants, genres, avatars
│   ├── utilities/                 # SRT subtitle parser
│   ├── utils/                     # ToastHelper
│   ├── validations/               # Form & password validators
│   └── widgets/                   # Shared reusable UI widgets
├── features/
│   ├── auth/                      # Email/Google auth & app-wide AuthCubit session
│   ├── main_layout/               # Bottom navigation shell & Home/Search/Discover/Profile tabs
│   ├── movies/                    # Home, Discover, Genre, Search, Details & Progress Tracker
│   ├── onboarding/                # Onboarding flow & completion persistence
│   ├── profile/                   # Update profile, account deletion, wishlist & history
│   └── torrent_player/            # Torrent streaming, playback progress & SubDL subtitles
├── l10n/                          # English & Arabic ARB files and generated localizations
├── providers/                     # ConfigProvider (ChangeNotifier) for app locale
└── main.dart
```

## Tech Stack

- **State Management**: `flutter_bloc`, `equatable`, `provider` (locale)
- **Dependency Injection**: `get_it`, `injectable`, `injectable_generator`, `build_runner`
- **Backend & Storage**: `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`, `shared_preferences`
- **Networking & Media**: `http`, `libtorrent_flutter`, `video_player`, `chewie`, `archive`, `path_provider`, `wakelock_plus`
- **UI**: `skeletonizer`, `page_transition`, `animated_toggle_switch`, `phone_form_field`, `fluttertoast`

## Getting Started

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Generate localizations**
   ```bash
   flutter gen-l10n
   ```

3. **Generate DI code (when modifying `@injectable` / `@LazySingleton` classes)**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```
https://drive.google.com/file/d/1UfqhTNEUAz_KjBjR5194jeT3LATziORo/view
