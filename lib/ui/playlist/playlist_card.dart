import 'package:flutter/material.dart';
import 'package:symphony_music_app/models/playlist.dart';

class PlaylistCard extends StatelessWidget {
  final Playlist playlist;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PlaylistCard({
    super.key,
    required this.playlist,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // simple visual inspired by Spotify playlist card
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[850],
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 6),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // top area: thumbnail / gradient box
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.greenAccent.withOpacity(0.9),
                      Colors.greenAccent.withOpacity(0.4),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Icon(Icons.queue_music, size: 48, color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              playlist.playlistName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${playlist.songIds.length} bài hát',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                PopupMenuButton<int>(
                  color: Colors.grey[900],
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.white70,
                    size: 18,
                  ),
                  onSelected: (v) {
                    if (v == 1 && onEdit != null) onEdit!();
                    if (v == 2 && onDelete != null) onDelete!();
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(value: 1, child: Text('Sửa')),
                    const PopupMenuItem(value: 2, child: Text('Xóa')),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
