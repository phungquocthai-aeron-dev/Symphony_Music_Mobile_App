import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/music_player_provider.dart';
import 'providers/playback_options_provider.dart';
import 'providers/playback_progress_provider.dart';
import 'package:symphony_music_app/core/theme.dart';
import 'services/audio_service.dart';
import 'app_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AudioService()),
        ChangeNotifierProvider(
          create: (context) =>
              PlaybackOptionsProvider(context.read<AudioService>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              PlaybackProgressProvider(context.read<AudioService>()),
        ),
        ChangeNotifierProvider(create: (_) => MusicPlayerProvider()),
      ],

      child: MaterialApp.router(
        title: 'Symphony',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,

        routerConfig: appRouter,
      ),
    );
  }
}
