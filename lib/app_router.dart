import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/ui/album/album_detail_screen.dart';
import 'package:symphony_music_app/ui/album/edit_album_screen.dart';
import 'package:symphony_music_app/ui/album/user_albums_screen.dart';
import 'package:symphony_music_app/ui/example.dart';
import 'package:symphony_music_app/ui/home.dart';
import 'package:symphony_music_app/ui/library.dart';
import 'package:symphony_music_app/ui/favorite.dart';
import 'package:symphony_music_app/ui/lyric/lyric.dart';
import 'package:symphony_music_app/ui/search_home_screen.dart';
import 'package:symphony_music_app/ui/singer/singer_detail.dart';
import 'package:symphony_music_app/ui/song/edit_song_screen.dart';
import 'package:symphony_music_app/ui/song/song.dart';
import 'package:symphony_music_app/ui/main_layout.dart';
import 'package:symphony_music_app/ui/song/user_songs_screen.dart';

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
          builder: (context, state) => ExampleScreen(),
        ),
        // GoRoute(
        //   path: '/playlist',
        //   name: 'playlist',
        //   builder: (context, state) => FavoriteScreen(),
        // ),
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
          path: '/my-songs',
          name: 'my_songs',
          builder: (context, state) => UserSongsScreen(),
        ),
        GoRoute(
          path: '/my-songs/new',
          name: 'song_new',
          builder: (context, state) => EditSongScreen(),
        ),
        GoRoute(
          path: '/my-songs/edit/:id',
          name: 'song_edit',
          builder: (context, state) {
            final songId = state.pathParameters['id']!;
            final song = context.read<SongsManager>().findById(songId);
            return EditSongScreen(song: song);
          },
        ),
        GoRoute(
          path: '/my-albums',
          name: 'my_albums',
          builder: (context, state) => UserAlbumsScreen(),
        ),
        GoRoute(
          path: '/albums/detail/:id',
          name: 'album_detail',
          builder: (context, state) {
            final albumId = state.pathParameters['id']!;
            return AlbumDetailScreen(albumId: albumId);
          },
        ),
        GoRoute(
          path: '/my-albums/new',
          name: 'album_new',
          builder: (context, state) => EditAlbumScreen(),
        ),
        GoRoute(
          path: '/my-albums/edit/:id',
          name: 'album_edit',
          builder: (context, state) {
            final albumId = state.pathParameters['id']!;
            final album = context.read<AlbumsManager>().findById(albumId);
            return EditAlbumScreen(album: album);
          },
        ),

        // GoRoute(
        //   path: '/song/:id',
        //   name: 'song',
        //   builder: (context, state) {
        //     final idStr = state.pathParameters['id'];
        //     if (idStr == null) {
        //       return const Scaffold(
        //         body: Center(child: Text('ID không hợp lệ')),
        //       );
        //     }

        //     final id = int.tryParse(idStr);
        //     if (id == null) {
        //       return const Scaffold(
        //         body: Center(child: Text('ID không hợp lệ')),
        //       );
        //     }

        //     final song = SongsManager().findById(id);

        //     if (song == null) {
        //       return const Scaffold(
        //         body: Center(child: Text('Không tìm thấy bài hát')),
        //       );
        //     }

        //     return SongScreen(song: song);
        //   },
        // ),
      ],
    ),
  ],

  debugLogDiagnostics: true,
);
