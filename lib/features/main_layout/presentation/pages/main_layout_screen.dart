import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/di/dependency_injection.dart';
import 'package:movies_app/core/sources/genres_ids.dart';
import 'package:movies_app/features/main_layout/presentation/pages/tabs/discover_tab.dart';
import 'package:movies_app/features/main_layout/presentation/pages/tabs/home_tab.dart';
import 'package:movies_app/features/main_layout/presentation/pages/tabs/profile_tab.dart';
import 'package:movies_app/features/main_layout/presentation/pages/tabs/search_tab.dart';
import 'package:movies_app/features/movies/presentation/cubit/discover_cubit.dart';
import 'package:movies_app/features/movies/presentation/cubit/home_cubit.dart';
import 'package:movies_app/features/movies/presentation/cubit/search_cubit.dart';
import 'package:movies_app/features/profile/presentation/cubit/profile_tab_cubit.dart';

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  static const List<Widget> _tabs = [
    HomeTab(),
    SearchTab(),
    DiscoverTab(),
    ProfileTab(),
  ];

  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<HomeCubit>()..loadMovies()),
        BlocProvider(create: (_) => getIt<SearchCubit>()),
        BlocProvider(
          create: (_) =>
              getIt<DiscoverCubit>()..loadMoviesByGenre(GenresIds.genres.first),
        ),
        BlocProvider(create: (_) => getIt<ProfileTabCubit>()),
      ],
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: _tabs[_selectedTab],
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            child: BottomNavigationBar(
              onTap: (index) => setState(() => _selectedTab = index),
              currentIndex: _selectedTab,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: 'Search',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.explore),
                  label: 'Discover',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
