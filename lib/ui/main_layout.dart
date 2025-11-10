import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/models/song.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/bottom_navigation_bar.dart';
import '../widgets/music_control_bar.dart';

class MainLayout extends StatefulWidget {
  final Widget child; // nội dung thay đổi theo từng route con
  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  // Cập nhật chỉ số tab dựa trên route hiện tại
  void _updateCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/home')) {
      _currentIndex = 0;
    } else if (location.startsWith('/search_home')) {
      _currentIndex = 1;
    } else if (location.startsWith('/library')) {
      _currentIndex = 2;
    } else if (location.startsWith('/playlist')) {
      _currentIndex = 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    _updateCurrentIndex(context);

    return Scaffold(
      body: Stack(
        children: [
          // Nội dung
          Positioned.fill(top: 100, child: widget.child),

          // AppBar
          Positioned(top: 0, left: 0, right: 0, child: CustomAppBar()),

          // Thanh điều khiển nhạc
          Positioned(
            left: 0,
            right: 0,
            bottom: 60,
            child: Selector<MusicPlayerProvider, Song?>(
              selector: (_, provider) => provider.currentSong,
              builder: (context, song, _) {
                if (song == null) return const SizedBox.shrink();
                return MusicControlBar();
              },
            ),
          ),

          // Bottom navigation bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomBottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() => _currentIndex = index);
                switch (index) {
                  case 0:
                    context.go('/home');
                    break;
                  case 1:
                    context.go('/search_home');
                    break;
                  case 2:
                    context.go('/library');
                    break;
                  case 3:
                    context.go('/favorite');
                    break;
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
