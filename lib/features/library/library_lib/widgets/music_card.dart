import 'package:flutter/material.dart';
import 'package:symphony_music_app/models/song.dart';

class MusicCard extends StatelessWidget {
  final Song song;

  const MusicCard({Key? key, required this.song}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadiusGeometry.circular(8),
          child: Image.network(
            "https:10.0.2.2:8090/api/files/songs/$song.id/$song.songImgUrl",
            height: 100,
            width: 100,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          song.songName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(song.author, style: TextStyle(color: Colors.grey.shade700)),
      ],
    );
  }
}
