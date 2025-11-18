import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/core/constants.dart';
import '../../models/song.dart';
import '../../managers/songs_manager.dart';

class UserSongListTile extends StatelessWidget {
  final Song song;

  const UserSongListTile({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(song.songName),
      subtitle: Text(song.author),
      leading: CircleAvatar(
        backgroundImage: song.songImgUrl.isNotEmpty
            ? NetworkImage(song.songImgUrl)
            : null,
        child: song.songImgUrl.isEmpty ? const Icon(Icons.music_note) : null,
      ),
      trailing: SizedBox(
        width: 150,
        child: Row(
          children: [
            // ==== EDIT ====
            IconButton(
              icon: const Icon(Icons.edit),
              color: AppColors.blueColor,
              onPressed: () async {
                await context.push('/my-songs/edit/${song.id}');
                // Không cần callback, Provider tự động cập nhật
              },
            ),

            // ==== TOGGLE ACTIVE ====
            IconButton(
              icon: Icon(
                song.isActive ? Icons.visibility_off : Icons.visibility,
              ),
              color: song.isActive ? Colors.orange : Colors.green,
              onPressed: () async {
                final action = song.isActive ? "vô hiệu hóa" : "kích hoạt";
                final confirm = await showDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(
                      "${action[0].toUpperCase()}${action.substring(1)} bài hát",
                    ),
                    content: Text(
                      "Bạn có chắc muốn $action bài hát '${song.songName}'?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(
                            dialogContext,
                            rootNavigator: true,
                          ).pop(false);
                        },
                        child: const Text("Hủy"),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(
                            dialogContext,
                            rootNavigator: true,
                          ).pop(true);
                        },
                        child: const Text("Xác nhận"),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  final songsManager = context.read<SongsManager>();
                  final success = await songsManager.updateActive(
                    song.id!,
                    !song.isActive,
                  );

                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          song.isActive
                              ? "Đã vô hiệu hóa bài hát"
                              : "Đã kích hoạt bài hát",
                        ),
                      ),
                    );
                  }
                }
              },
            ),

            // ==== DELETE ====
            IconButton(
              icon: const Icon(Icons.delete),
              color: Colors.red,
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text("Xóa bài hát"),
                    content: Text(
                      "Bạn có chắc muốn xóa bài hát '${song.songName}'?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(
                            dialogContext,
                            rootNavigator: true,
                          ).pop(false);
                        },
                        child: const Text("Hủy"),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(
                            dialogContext,
                            rootNavigator: true,
                          ).pop(true);
                        },
                        child: const Text("Xóa"),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  final songsManager = context.read<SongsManager>();
                  await songsManager.deleteSong(song.id!);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã xóa bài hát')),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
