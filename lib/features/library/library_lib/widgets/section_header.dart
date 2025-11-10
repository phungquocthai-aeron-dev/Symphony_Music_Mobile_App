import 'package:flutter/material.dart';
// import 'package:symphony_music_app/models/song.dart';

class SectionHeader extends StatelessWidget {
  // final Song song;
  final String title;

  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
