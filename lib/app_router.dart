import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/models/playlist.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import 'package:symphony_music_app/ui/album/album_detail_screen.dart';
import 'package:symphony_music_app/ui/album/edit_album_screen.dart';
import 'package:symphony_music_app/ui/album/user_albums_screen.dart';

import 'package:symphony_music_app/ui/home.dart';
import 'package:symphony_music_app/ui/favorite.dart';
import 'package:symphony_music_app/ui/lyric/lyric.dart';
import 'package:symphony_music_app/ui/playlist/playlist_screen.dart';
import 'package:symphony_music_app/ui/playlist/playlist_song.dart';

import 'package:symphony_music_app/ui/profile/profile_screen.dart';
import 'package:symphony_music_app/ui/search/search_home_screen.dart';
import 'package:symphony_music_app/ui/search/search_screen.dart';
import 'package:symphony_music_app/ui/singer/singer_detail.dart';
import 'package:symphony_music_app/ui/song/edit_song_screen.dart';
import 'package:symphony_music_app/ui/song/song.dart';
import 'package:symphony_music_app/ui/main_layout.dart';
import 'package:symphony_music_app/ui/song/user_songs_screen.dart';

// Auth
import 'package:symphony_music_app/ui/auth/auth_screen.dart';
import 'package:symphony_music_app/ui/auth/login_screen.dart';
import 'package:symphony_music_app/ui/auth/signup_screen.dart';
import 'package:symphony_music_app/ui/welcome_screen.dart';

final authManager = AuthManager();
final GoRouter appRouter = GoRouter(
  initialLocation: '/welcome',
  debugLogDiagnostics: true,
  refreshListenable: authManager,
  redirect: (context, state) {
    final auth = context.read<AuthManager>();
    final isLoggedIn = auth.isAuth;
    final isAtAuthFlow =
        state.fullPath?.startsWith('/auth') == true ||
        state.fullPath == '/login' ||
        state.fullPath == '/signup';

    if (state.fullPath == '/welcome') {
      return null; // không redirect, luôn cho phép vào welcome
    }

    // CASE 1: ĐÃ LOGIN → KHÔNG CHO VÀO AUTH
    if (isLoggedIn && isAtAuthFlow) {
      return '/home';
    }

    // CASE 2: CHƯA LOGIN → KHÔNG CHO VÀO APP CHÍNH
    if (!isLoggedIn && !isAtAuthFlow) {
      return '/auth';
    }

    // CASE 3: ĐÚNG VỊ TRÍ → KHÔNG REDIRECT
    return null;
  },

  routes: [
    GoRoute(path: '/welcome', builder: (_, __) => WelcomeScreen()),
    GoRoute(
      path: '/auth',
      name: 'auth',
      builder: (context, state) => AuthScreen(),
    ),
    GoRoute(
      path: '/auth/login',
      name: 'login',
      builder: (context, state) => LoginScreen(),
    ),
    GoRoute(
      path: '/auth/signup',
      name: 'signup',
      builder: (context, state) => SignUpScreen(),
    ),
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
          path: '/search_screen',
          name: 'search_screen',
          builder: (context, state) => SearchScreen(),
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
          pageBuilder: (context, state) {
            final extraSong = state.extra as Song?;
            final id = state.pathParameters['id'];
            final songsManager = context.read<SongsManager>();
            final song =
                extraSong ?? (id != null ? songsManager.findById(id) : null);

            final child = song == null
                ? const Scaffold(
                    body: Center(child: Text('Không tìm thấy bài hát')),
                  )
                : SongScreen(song: song);

            return CustomTransitionPage(
              child: child,
              transitionDuration: const Duration(milliseconds: 1200),
              reverseTransitionDuration: const Duration(milliseconds: 1200),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final slideIn =
                        Tween<Offset>(
                          begin: const Offset(0, 1),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                            reverseCurve: Curves.easeInCubic,
                          ),
                        );

                    final fade = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOut,
                      reverseCurve: Curves.easeIn,
                    );

                    return SlideTransition(
                      position: slideIn,
                      child: FadeTransition(opacity: fade, child: child),
                    );
                  },
            );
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

        //profile
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => ProfileScreen(),
        ),

        // Playlist
        GoRoute(
          path: '/playlist',
          name: 'playlist',
          builder: (context, state) {
            final playlist = state.extra as Playlist;
            return PlaylistSongsScreen(playlist: playlist);
          },
        ),
      ],
    ),
  ],
);
