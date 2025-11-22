import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/models/album.dart';
import '../../managers/albums_manager.dart';
import 'user_album_list_tile.dart';

class UserAlbumsScreen extends StatefulWidget {
  const UserAlbumsScreen({super.key});

  @override
  State<UserAlbumsScreen> createState() => _UserAlbumsScreenState();
}

class _UserAlbumsScreenState extends State<UserAlbumsScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAlbums();
    });
  }

  Future<void> _loadAlbums() async {
    setState(() => _isLoading = true);
    await context.read<AlbumsManager>().fetchAlbums();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Albums của bạn"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await context.push('/my-albums/new');
              if (result == true) {
                _loadAlbums();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Consumer<AlbumsManager>(
              builder: (context, albumsManager, _) {
                return FutureBuilder<List<Album>>(
                  future: albumsManager.findAlbumsByOwnerSinger(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Lỗi: ${snapshot.error}'));
                    }

                    final ownerAlbums = snapshot.data ?? [];

                    if (ownerAlbums.isEmpty) {
                      return const Center(child: Text("Bạn chưa có album nào"));
                    }

                    return RefreshIndicator(
                      onRefresh: _loadAlbums,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 150),
                        itemCount: ownerAlbums.length,
                        itemBuilder: (_, i) => Column(
                          children: [
                            UserAlbumListTile(album: ownerAlbums[i]),
                            const Divider(),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
