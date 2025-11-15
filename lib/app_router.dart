import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/ui/home.dart';
import 'package:symphony_music_app/ui/library.dart';
import 'package:symphony_music_app/ui/favorite.dart';
import 'package:symphony_music_app/ui/lyric/lyric.dart';
import 'package:symphony_music_app/ui/search/search_home_screen.dart';
import 'package:symphony_music_app/ui/search/search_screen.dart';
import 'package:symphony_music_app/ui/singer/singer_detail.dart';
import 'package:symphony_music_app/ui/song/song.dart';
import 'package:symphony_music_app/ui/main_layout.dart';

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
          builder: (context, state) => LibraryScreen(),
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
);
