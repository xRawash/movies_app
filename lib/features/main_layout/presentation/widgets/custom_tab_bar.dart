import 'package:flutter/material.dart';
import 'package:movies_app/features/main_layout/presentation/widgets/custom_tab_item.dart';

class CustomTabBar extends StatelessWidget {
  const CustomTabBar({
    super.key,
    required this.genres,
    required this.selectedGenre,
    required this.selectedBgColor,
    required this.unselectedBgColor,
    required this.selectedFgColor,
    required this.unSelectedFgColor,
    this.onSelectedGenreChanged,
  });

  final List<String> genres;
  final String selectedGenre;
  final Color selectedBgColor;
  final Color unselectedBgColor;
  final Color selectedFgColor;
  final Color unSelectedFgColor;
  final void Function(String genre)? onSelectedGenreChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: genres.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final genre = genres[index];
          final isSelected = genre == selectedGenre;
          return GestureDetector(
            onTap: () => onSelectedGenreChanged?.call(genre),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              child: CustomTabItem(
                genre: genre,
                isSelected: isSelected,
                selectedBgColor: selectedBgColor,
                unselectedBgColor: unselectedBgColor,
                selectedFgColor: selectedFgColor,
                unSelectedFgColor: unSelectedFgColor,
              ),
            ),
          );
        },
      ),
    );
  }
}
