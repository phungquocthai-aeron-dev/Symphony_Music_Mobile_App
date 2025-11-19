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
  List<Album> _ownerAlbums = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAlbums();
    });
  }

  Future<void> _loadAlbums() async {
    setState(() => _isLoading = true);

    final albumsManager = context.read<AlbumsManager>();

    await albumsManager.fetchAlbums();

    final ownerAlbums = await albumsManager.findAlbumsByOwnerSinger();

    if (!mounted) return;

    setState(() {
      _ownerAlbums = ownerAlbums;
      _isLoading = false;
    });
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
              if (result == true) _loadAlbums();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ownerAlbums.isEmpty
          ? const Center(child: Text("Bạn chưa có album nào"))
          : RefreshIndicator(
              onRefresh: _loadAlbums,
              child: ListView.builder(
                itemCount: _ownerAlbums.length,
                itemBuilder: (_, i) => Column(
                  children: [
                    UserAlbumListTile(album: _ownerAlbums[i]),
                    const Divider(),
                  ],
                ),
              ),
            ),
    );
  }
}
