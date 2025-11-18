import 'package:flutter/material.dart';
import 'package:symphony_music_app/ui/favorite.dart';
import '../ui/home.dart';
import '../ui/search/search_home_screen.dart';
import '../ui/library.dart';

class BodyContent extends StatelessWidget {
  final int currentIndex;

  const BodyContent({Key? key, required this.currentIndex}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    switch (currentIndex) {
      case 0:
        return HomeScreen();
      case 1:
        return SearchHomeScreen();
      case 2:
        return LibraryScreen();
      case 3:
        return FavoriteSongsScreen();
      default:
        return HomeScreen();
    }
  }
}
