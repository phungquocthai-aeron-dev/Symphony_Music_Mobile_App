import 'package:flutter/material.dart';
import '../models/song.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final VoidCallback onPlay;

  const SongTile({Key? key, required this.song, required this.onPlay})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          song.songImgUrl,
          width: 55,
          height: 55,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.music_note, color: Colors.white54, size: 40),
        ),
      ),
      title: Text(
        song.songName,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        song.author,
        style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
      ),
      trailing: IconButton(
        icon: const Icon(
          Icons.play_circle_fill,
          color: Colors.greenAccent,
          size: 36,
        ),
        onPressed: onPlay,
      ),
    );
  }
}
