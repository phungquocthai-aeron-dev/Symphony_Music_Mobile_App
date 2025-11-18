import 'dart:async' show StreamController;

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/managers/categories_manager.dart';
import 'package:symphony_music_app/managers/favorites_manager.dart';
import 'package:symphony_music_app/managers/follows_manager.dart';
import 'package:symphony_music_app/managers/playlists_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/managers/users_manager.dart';
import 'package:symphony_music_app/providers/playlist_song_provider.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import 'providers/music_player_provider.dart';
import 'app_router.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final StreamController<NotificationResponse> selectNotificationStream =
    StreamController<NotificationResponse>.broadcast();

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  final bool granted =
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled() ??
      false;

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (response) {
      selectNotificationStream.add(response);
    },
  );

  final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  final bool? grantedNotificationPermission = await androidImplementation
      ?.requestNotificationsPermission();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MusicPlayerProvider()),
        ChangeNotifierProvider(create: (_) => PlaylistsProvider()),
        ChangeNotifierProvider(create: (_) => SongsManager()),
        ChangeNotifierProvider(create: (_) => SingersManager()),
        ChangeNotifierProvider(create: (_) => AlbumsManager()),
        ChangeNotifierProvider(create: (_) => PlaylistsManager()),
        ChangeNotifierProvider(create: (_) => FavoritesManager()),
        ChangeNotifierProvider(create: (_) => FollowManager()),
        ChangeNotifierProvider(create: (_) => UsersManager()),
        ChangeNotifierProvider(create: (_) => CategoriesManager()),
        ChangeNotifierProvider(create: (_) => AuthManager()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp.router(
            title: 'Groovy',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              primaryColor: themeProvider.primaryColor,
              brightness: themeProvider.isDarkMode
                  ? Brightness.dark
                  : Brightness.light,
              scaffoldBackgroundColor: themeProvider.isDarkMode
                  ? Colors.black
                  : Colors.white,
              appBarTheme: AppBarTheme(
                backgroundColor: themeProvider.primaryColor,
              ),
              textTheme: TextTheme(
                bodyMedium: TextStyle(
                  color: themeProvider.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ),
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
