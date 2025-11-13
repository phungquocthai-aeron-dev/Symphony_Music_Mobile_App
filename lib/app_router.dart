import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/models/playlist.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/ui/home.dart';
import 'package:symphony_music_app/ui/library.dart';
import 'package:symphony_music_app/ui/favorite.dart';
import 'package:symphony_music_app/ui/lyric/lyric.dart';
import 'package:symphony_music_app/ui/playlist/playlist_screen.dart';
import 'package:symphony_music_app/ui/search_home_screen.dart';
import 'package:symphony_music_app/ui/singer/singer_detail.dart';
import 'package:symphony_music_app/ui/song/song.dart';
import 'package:symphony_music_app/ui/main_layout.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',

  routes: [
    ShellRoute(
      builder: (context, state, child) => MainLayout(child: child),
      routes: [
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => HomeScreen(),
        ),

        GoRoute(
          path: '/search_home',
          name: 'search_home',
          builder: (context, state) => SearchHomeScreen(),
        ),
        GoRoute(
          path: '/library',
          name: 'library',
          builder: (context, state) => PlaylistsScreen(),
        ),
        GoRoute(
          path: '/favorite',
          name: 'favorite',
          builder: (context, state) => FavoriteSongsScreen(),
        ),
        GoRoute(
          path: '/lyric',
          name: 'lyric',
          builder: (context, state) => LyricScreen(),
        ),
        GoRoute(
          path: '/singer/:id',
          name: 'singer_detail',
          builder: (context, state) {
            final id = state.pathParameters['id'];
            if (id == null || id.isEmpty) {
              return const Scaffold(
                body: Center(child: Text('ID không hợp lệ')),
              );
            }
            return SingerDetailScreen(singerId: id);
          },
        ),
        GoRoute(
          path: '/song/:id',
          name: 'song',
          builder: (context, state) {
            final extraSong = state.extra as Song?;
            final id = state.pathParameters['id'];

            final songsManager = context.read<SongsManager>();
            final song =
                extraSong ?? (id != null ? songsManager.findById(id) : null);

            if (song == null) {
              return const Scaffold(
                body: Center(child: Text('Không tìm thấy bài hát')),
              );
            }
            return SongScreen(song: song);
          },
        ),
      ],
    ),
  ],

  debugLogDiagnostics: true,
);
