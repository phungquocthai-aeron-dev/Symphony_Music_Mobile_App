import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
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
    await context.read<AlbumsManager>().fetchAlbums(filteredByUser: true);
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final albumsManager = context.watch<AlbumsManager>();
    final albums = albumsManager.albums;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Albums của bạn"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await context.push('/my-albums/new');
              if (result == true) _loadAlbums();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : albums.isEmpty
          ? const Center(child: Text("Chưa có album nào"))
          : RefreshIndicator(
              onRefresh: _loadAlbums,
              child: ListView.builder(
                itemCount: albums.length,
                itemBuilder: (_, i) => Column(
                  children: [
                    UserAlbumListTile(album: albums[i]),
                    const Divider(),
                  ],
                ),
              ),
            ),
    );
  }
}
