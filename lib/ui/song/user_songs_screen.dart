import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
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
    // Load songs khi màn hình được khởi tạo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSongs();
    });
  }

  Future<void> _loadSongs() async {
    setState(() => _isLoading = true);
    await context.read<SongsManager>().fetchSongs(filteredByUser: true);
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
              // Refresh nếu có bài hát mới được thêm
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
              builder: (context, songsManager, child) {
                final songs = songsManager.songs;

                if (songs.isEmpty) {
                  return const Center(child: Text('Chưa có bài hát nào'));
                }

                return RefreshIndicator(
                  onRefresh: _loadSongs,
                  child: ListView.builder(
                    itemCount: songs.length,
                    itemBuilder: (_, i) => Column(
                      children: [
                        UserSongListTile(song: songs[i]),
                        const Divider(),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
