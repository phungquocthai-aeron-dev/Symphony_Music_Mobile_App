import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import '../../models/playlist.dart';
import '../../models/user.dart';
import '../../providers/playlist_song_provider.dart';
import '../favorite.dart';
import 'playlist_song.dart';
import 'playlist_form.dart';

enum SortOption { name, createdAt }

class PlaylistsScreen extends StatefulWidget {
  const PlaylistsScreen({Key? key}) : super(key: key);

  @override
  State<PlaylistsScreen> createState() => _PlaylistsScreenState();
}

class _PlaylistsScreenState extends State<PlaylistsScreen> {
  User? currentUser;
  bool isLoading = true;
  bool hasError = false;
  String searchQuery = "";
  SortOption sortOption = SortOption.name;

  late AuthManager _authManager;

  @override
  void initState() {
    super.initState();
    _authManager = context.read<AuthManager>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initUserAndPlaylists();
    });
  }

  Future<void> _initUserAndPlaylists() async {
    if (!mounted) return;
    try {
      final user = _authManager.user;
      print(user);

      if (user == null) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        return;
      }

      setState(() {
        currentUser = user;
      });

      final provider = context.read<PlaylistsProvider>();
      // Truyền userId hiện tại
      await provider.fetchPlaylists(currentUser!.id);

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Error initializing playlists: $e');
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  void _openPlaylist(BuildContext context, Playlist playlist) {
    if (playlist.playlistName == 'Danh sách yêu thích') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FavoriteSongsScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlaylistSongsScreen(playlist: playlist),
        ),
      );
    }
  }

  void _openAddPlaylistForm() {
    if (currentUser == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlaylistFormScreen(userId: currentUser!.id),
      ),
    );
  }

  void _deletePlaylist(Playlist playlist) {
    final provider = context.read<PlaylistsProvider>();
    provider.deletePlaylist(playlist.id!);
    setState(() {});
  }

  void _editPlaylist(Playlist playlist) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PlaylistFormScreen(userId: currentUser!.id, playlist: playlist),
      ),
    );
  }

  void _filterPlaylists(String query) {
    setState(() {
      searchQuery = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlaylistsProvider>();
    List<Playlist> playlists = provider.items
        .where(
          (p) =>
              p.playlistName.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();

    // Sắp xếp theo lựa chọn
    playlists.sort((a, b) {
      if (sortOption == SortOption.name) {
        return a.playlistName.toLowerCase().compareTo(
          b.playlistName.toLowerCase(),
        );
      } else {
        return b.createdAt.compareTo(a.createdAt); // mới nhất trước
      }
    });

    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.greenAccent),
        ),
      );
    }

    if (hasError) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text("Playlist của tôi"),
          backgroundColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        body: const Center(
          child: Text(
            "Không thể tải danh sách playlist.",
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Playlist của tôi"),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Row: Search + Thêm playlist + Sắp xếp
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: _filterPlaylists,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Tìm kiếm playlist",
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Colors.white54,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Nút sắp xếp dạng menu
                PopupMenuButton<SortOption>(
                  icon: const Icon(Icons.sort, color: Colors.white),
                  onSelected: (option) {
                    setState(() {
                      sortOption = option;
                    });
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: SortOption.name,
                      child: Text("Theo tên A→Z"),
                    ),
                    const PopupMenuItem(
                      value: SortOption.createdAt,
                      child: Text("Theo ngày thêm"),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.greenAccent,
                  onPressed: _openAddPlaylistForm,
                  child: const Icon(Icons.add, color: Colors.black),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Danh sách playlist
            Expanded(
              child: playlists.isEmpty
                  ? const Center(
                      child: Text(
                        "Bạn chưa có playlist nào.\nNhấn + để tạo mới.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: playlists.length,
                      itemBuilder: (context, index) {
                        final playlist = playlists[index];
                        return Card(
                          color: Colors.grey[850],
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 16,
                            ),
                            leading: const Icon(
                              Icons.queue_music,
                              color: Colors.greenAccent,
                            ),
                            title: Text(
                              playlist.playlistName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              "${playlist.songIds.length} bài hát",
                              style: const TextStyle(color: Colors.white54),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'Chỉnh sửa')
                                  _editPlaylist(playlist);
                                if (value == 'Xóa') _deletePlaylist(playlist);
                              },
                              color: Colors.grey[900],
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'Chỉnh sửa',
                                  child: Text('Chỉnh sửa'),
                                ),
                                PopupMenuItem(value: 'Xóa', child: Text('Xóa')),
                              ],
                            ),
                            onTap: () => _openPlaylist(context, playlist),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
