import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/models/singer.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';

class SongInfo extends StatelessWidget {
  final Song song;
  final List<Singer> singers;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const SongInfo({
    super.key,
    required this.song,
    required this.singers,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.songName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 4),

                Wrap(
                  spacing: 4,
                  children: [
                    for (int i = 0; i < singers.length; i++) ...[
                      Text(
                        singers[i].stageName,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                        ),
                      ),
                      if (i < singers.length - 1)
                        const Text(", ", style: TextStyle(color: Colors.grey)),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),

        IconButton(
          onPressed: onFavoriteToggle,
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: Colors.redAccent,
            size: 30,
          ),
        ),
      ],
    );
  }
}
