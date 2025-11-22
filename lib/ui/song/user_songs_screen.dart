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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSongs();
    });
  }

  Future<void> _loadSongs() async {
    setState(() => _isLoading = true);
    await context.read<SongsManager>().fetchSongs();
    if (mounted) {
      setState(() => _isLoading = false);
    }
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
                _loadSongs();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Consumer<SongsManager>(
              builder: (context, songsManager, _) {
                return FutureBuilder<List<Song>>(
                  future: songsManager.findSongsByOwnerSinger(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Lỗi: ${snapshot.error}'));
                    }

                    final ownerSongs = snapshot.data ?? [];

                    if (ownerSongs.isEmpty) {
                      return const Center(
                        child: Text('Bạn chưa đăng bài hát nào'),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _loadSongs,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 150),
                        itemCount: ownerSongs.length,
                        itemBuilder: (_, i) => Column(
                          children: [
                            UserSongListTile(song: ownerSongs[i]),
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
