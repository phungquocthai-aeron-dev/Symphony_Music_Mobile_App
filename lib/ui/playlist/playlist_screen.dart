import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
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
  ThemeProvider get theme => context.watch<ThemeProvider>();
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
      await provider.fetchPlaylists(currentUser!.id);

      setState(() {
        isLoading = false;
      });
    } catch (e) {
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

    // Lọc playlist
    List<Playlist> playlists = provider.items
        .where(
          (p) =>
              p.playlistName.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();

    // Sort
    playlists.sort((a, b) {
      if (sortOption == SortOption.name) {
        return a.playlistName.toLowerCase().compareTo(
          b.playlistName.toLowerCase(),
        );
      } else {
        return b.createdAt.compareTo(a.createdAt);
      }
    });

    /// Loading
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.greenAccent),
        ),
      );
    }

    /// Error
    if (hasError) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            "Không thể tải danh sách playlist.",
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, _) {
            return Scaffold(
              backgroundColor: Colors.black,
              body: RefreshIndicator(
                onRefresh: () async {
                  final provider = context.read<PlaylistsProvider>();
                  if (currentUser != null) {
                    await provider.fetchPlaylists(currentUser!.id);
                  }
                },
                child: CustomScrollView(
                  slivers: [
                    /// ------------------ APP BAR ------------------
                    SliverAppBar(
                      pinned: true,
                      expandedHeight: 200,
                      systemOverlayStyle: SystemUiOverlayStyle.light,
                      backgroundColor: Colors.greenAccent,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: themeProvider.backgroundGradient,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: 60,
                              left: 16,
                              right: 16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Playlist của tôi",
                                  style: TextStyle(
                                    color: themeProvider.textPrimary,
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "${playlists.length} playlist",
                                  style: TextStyle(
                                    color: themeProvider.textPrimary,
                                  ),
                                ),
                                const Spacer(),

                                /// Nút tạo playlist
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    CircleAvatar(
                                      radius: 25,
                                      backgroundColor:
                                          themeProvider.primaryColor,
                                      child: IconButton(
                                        icon: const Icon(
                                          Icons.add,
                                          color: Colors.black,
                                        ),
                                        onPressed: _openAddPlaylistForm,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    /// ------------------ SEARCH + SORT ------------------
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                onChanged: _filterPlaylists,
                                style: TextStyle(
                                  color: themeProvider.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: "Tìm kiếm playlist",
                                  hintStyle: TextStyle(
                                    color: themeProvider.textPrimary,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: themeProvider.textPrimary,
                                  ),
                                  filled: true,
                                  fillColor: themeProvider.darkGreyColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            PopupMenuButton<SortOption>(
                              icon: Icon(
                                Icons.sort,
                                color: themeProvider.primaryColor,
                              ),
                              color: Colors.grey[900],
                              onSelected: (option) {
                                setState(() {
                                  sortOption = option;
                                });
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: SortOption.name,
                                  child: Text("Theo tên A → Z"),
                                ),
                                PopupMenuItem(
                                  value: SortOption.createdAt,
                                  child: Text("Theo ngày tạo"),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    /// ------------------ DANH SÁCH PLAYLIST ------------------
                    playlists.isEmpty
                        ? SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Text(
                                "Bạn chưa có playlist nào.\nNhấn + để tạo mới.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final playlist = playlists[index];

                              return ListTile(
                                leading: Container(
                                  width: 55,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    color: Colors.white10,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.queue_music,
                                    color: themeProvider.primaryColor,
                                  ),
                                ),
                                title: Text(
                                  playlist.playlistName,
                                  style: TextStyle(
                                    color: themeProvider.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  "${playlist.songIds.length} bài hát",
                                  style: TextStyle(
                                    color: themeProvider.lightGreyColor,
                                  ),
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'Chỉnh sửa') {
                                      _editPlaylist(playlist);
                                    } else if (value == 'Xóa') {
                                      _deletePlaylist(playlist);
                                    }
                                  },
                                  color: Colors.grey[900],
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'Chỉnh sửa',
                                      child: Text('Chỉnh sửa'),
                                    ),
                                    PopupMenuItem(
                                      value: 'Xóa',
                                      child: Text('Xóa'),
                                    ),
                                  ],
                                ),
                                onTap: () => _openPlaylist(context, playlist),
                              );
                            }, childCount: playlists.length),
                          ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
