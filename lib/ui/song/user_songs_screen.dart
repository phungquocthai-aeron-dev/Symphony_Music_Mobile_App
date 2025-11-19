import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/models/song.dart';
import '../../managers/songs_manager.dart';
import 'user_song_list_tile.dart';

class UserSongsScreen extends StatefulWidget {
  const UserSongsScreen({super.key});

  @override
  State<UserSongsScreen> createState() => _UserSongsScreenState();
}

class _UserSongsScreenState extends State<UserSongsScreen> {
  bool _isLoading = false;
  List<Song> _ownerSongs = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSongs();
    });
  }

  Future<void> _loadSongs() async {
    setState(() => _isLoading = true);

    final songsManager = context.read<SongsManager>();

    await songsManager.fetchSongs();
    final ownerSongs = await songsManager.findSongsByOwnerSinger();

    if (!mounted) return;

    setState(() {
      _ownerSongs = ownerSongs;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bài hát của bạn'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await context.push('/my-songs/new');
              if (result == true) {
                _loadSongs(); // refresh lại
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ownerSongs.isEmpty
          ? const Center(child: Text('Bạn chưa đăng bài hát nào'))
          : RefreshIndicator(
              onRefresh: _loadSongs,
              child: ListView.builder(
                itemCount: _ownerSongs.length,
                itemBuilder: (_, i) => Column(
                  children: [
                    UserSongListTile(song: _ownerSongs[i]),
                    const Divider(),
                  ],
                ),
              ),
            ),
    );
  }
}
