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
            IconButton(
              icon: const Icon(Icons.edit),
              color: AppColors.blueColor,
              onPressed: () async {
                await context.push('/my-albums/edit/${album.id}');
              },
            ),
            IconButton(
              icon: Icon(
                album.isActive ? Icons.visibility_off : Icons.visibility,
              ),
              color: album.isActive ? Colors.orange : Colors.green,
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Thay đổi trạng thái album"),
                    content: Text(
                      album.isActive
                          ? "Vô hiệu hóa album '${album.albumName}'?"
                          : "Kích hoạt album '${album.albumName}'?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text("Hủy"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text("Xác nhận"),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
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
            IconButton(
              icon: const Icon(Icons.delete),
              color: Colors.red,
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Xóa album"),
                    content: Text("Xóa album '${album.albumName}'?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text("Hủy"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text("Xóa"),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await context.read<AlbumsManager>().deleteAlbum(album.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
