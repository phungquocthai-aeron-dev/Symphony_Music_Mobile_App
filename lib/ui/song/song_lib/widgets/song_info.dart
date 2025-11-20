import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';

class SongInfo extends StatelessWidget {
  final Song song;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const SongInfo({
    super.key,
    required this.song,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final singerManager = context.watch<SingersManager>();
    final singers = singerManager.findByIds(song.singerIds);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên bài hát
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

                // Danh sách ca sĩ
                Wrap(
                  spacing: 4,
                  runSpacing: 2,
                  children: [
                    for (int i = 0; i < singers.length; i++) ...[
                      GestureDetector(
                        onTap: () {
                          // Điều hướng đến trang ca sĩ nếu cần
                          // context.push('/singer/${singers[i].id}');
                        },
                        child: Text(
                          singers[i].stageName,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (i < singers.length - 1)
                        const Text(
                          ', ',
                          style: TextStyle(fontSize: 15, color: Colors.grey),
                        ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),

        // Nút yêu thích
        if (onFavoriteToggle != null)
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
