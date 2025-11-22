import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/album.dart';
import '../../managers/albums_manager.dart';
import '../../core/constants.dart';

class UserAlbumListTile extends StatelessWidget {
  final Album album;

  const UserAlbumListTile({super.key, required this.album});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: album.albumImgUrl.isNotEmpty
            ? NetworkImage(album.albumImgUrl)
            : null,
        child: album.albumImgUrl.isEmpty ? const Icon(Icons.album) : null,
      ),
      title: Text(album.albumName),
      subtitle: Text(album.description),
      trailing: SizedBox(
        width: 150,
        child: Row(
          children: [
            // ==== EDIT ====
            IconButton(
              icon: const Icon(Icons.edit),
              color: AppColors.blueColor,
              onPressed: () async {
                await context.push('/my-albums/edit/${album.id}');
              },
            ),

            // ==== TOGGLE ACTIVE ====
            IconButton(
              icon: Icon(
                album.isActive ? Icons.visibility_off : Icons.visibility,
              ),
              color: album.isActive ? Colors.orange : Colors.green,
              onPressed: () async {
                final action = album.isActive ? "vô hiệu hóa" : "kích hoạt";
                final confirm = await showDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(
                      "${action[0].toUpperCase()}${action.substring(1)} album",
                    ),
                    content: Text(
                      "Bạn có chắc muốn $action album '${album.albumName}'?",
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
                  final albumsManager = context.read<AlbumsManager>();
                  final success = await albumsManager.updateActive(
                    album.id!,
                    !album.isActive,
                  );

                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          album.isActive
                              ? "Đã vô hiệu hóa album"
                              : "Đã kích hoạt album",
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
                    title: const Text("Xóa album"),
                    content: Text(
                      "Bạn có chắc muốn xóa album '${album.albumName}'?",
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
                  final albumsManager = context.read<AlbumsManager>();
                  await albumsManager.deleteAlbum(album.id!);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã xóa album')),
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
