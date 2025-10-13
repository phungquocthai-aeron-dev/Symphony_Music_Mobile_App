import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/main_layout.dart';
import 'providers/music_player_provider.dart';
import 'package:symphony_music_app/core/theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => MusicPlayerProvider())],
      child: MaterialApp(
        title: 'Symphony',
        theme: AppTheme.darkTheme,
        home: MainLayout(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
