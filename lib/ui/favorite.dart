import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/models/user.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import '../../models/song.dart';
import '../../providers/music_player_provider.dart';
import '../../services/favorites_service.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/play_mode_modal.dart';

class FavoriteSongsScreen extends StatefulWidget {
  const FavoriteSongsScreen({Key? key}) : super(key: key);

  @override
  State<FavoriteSongsScreen> createState() => _FavoriteSongsScreenState();
}

class _FavoriteSongsScreenState extends State<FavoriteSongsScreen> {
  final FavoritesService _favoritesService = FavoritesService();
  ThemeProvider get theme => context.watch<ThemeProvider>();
  late AuthManager _authManager;
  List<Song> favoriteSongs = [];
  List<Song> filteredSongs = [];
  bool isLoading = true;
  bool hasError = false;
  String sortType = "Ngày thêm";
  String searchQuery = "";
  User? currentUser;

  @override
  void initState() {
    super.initState();
    _authManager = context.read<AuthManager>();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final user = await _authManager.user;
      print(user);
      if (user == null) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        return;
      }

      final favorites = await _favoritesService.fetchFavoriteSongsByUser(
        user.id,
      );
      setState(() {
        currentUser = user;
        favoriteSongs = favorites;
        filteredSongs = favorites;
        isLoading = false;
      });
    } catch (e) {
      print("Error loading favorites: $e");
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  void sortSongs(String type) {
    setState(() {
      sortType = type;
      if (type == "Tên bài hát") {
        filteredSongs.sort((a, b) => a.songName.compareTo(b.songName));
      } else if (type == "Ca sĩ") {
        filteredSongs.sort((a, b) => a.author.compareTo(b.author));
      } else {
        filteredSongs = List.from(favoriteSongs);
      }
    });
  }

  void showSongOptions(BuildContext context, Song song) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black.withOpacity(0.95),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.favorite_border, color: Colors.white),
                title: const Text(
                  "Xóa khỏi yêu thích",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  if (currentUser == null) return;
                  final success = await _favoritesService.removeFavorite(
                    currentUser!.id,
                    song.id!,
                  );

                  if (success) {
                    setState(() {
                      favoriteSongs.remove(song);
                      filteredSongs.remove(song);
                    });
                  }

                  Navigator.pop(context);
                },
              ),
              const Divider(color: Colors.white24),
              ListTile(
                leading: const Icon(Icons.playlist_add, color: Colors.white),
                title: const Text(
                  "Thêm vào playlist",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showPlaylistSelector(context, song);
                },
              ),
              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }

  void _showPlaylistSelector(BuildContext context, Song song) {
    final playlists = [
      'Chill',
      'Lofi',
      'Remix',
      'Buổi tối',
      'Tập gym siêu cháy',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black.withOpacity(0.95),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ListView.builder(
          shrinkWrap: true,
          itemCount: playlists.length,
          itemBuilder: (context, index) {
            final name = playlists[index];
            return ListTile(
              leading: const Icon(Icons.queue_music, color: Colors.white),
              title: Text(name, style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.greenAccent.withOpacity(0.8),
                    content: Text(
                      'Đã thêm "${song.songName}" vào playlist "$name"',
                      style: const TextStyle(color: Colors.black87),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void filterSongs(String query) {
    setState(() {
      searchQuery = query;
      filteredSongs = favoriteSongs
          .where(
            (song) =>
                song.songName.toLowerCase().contains(query.toLowerCase()) ||
                song.author.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = context.watch<MusicPlayerProvider>();

    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.greenAccent),
        ),
      );
    }

    if (hasError) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            "Không thể tải danh sách yêu thích.",
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: RefreshIndicator(
              onRefresh: _loadFavorites,
              color: themeProvider.primaryColor,
              child: CustomScrollView(
                slivers: [
                  /// AppBar
                  SliverAppBar(
                    pinned: true,
                    expandedHeight: 200,
                    backgroundColor: themeProvider.primaryColor,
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
                                "Bài hát đã thích",
                                style: TextStyle(
                                  color: themeProvider.textPrimary,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "${favoriteSongs.length} bài hát",
                                style: TextStyle(
                                  color: themeProvider.textPrimary,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      musicProvider.playModeIcon,
                                      color: musicProvider.playModeColor,
                                    ),
                                    onPressed: () {
                                      final provider = context
                                          .read<MusicPlayerProvider>();
                                      showPlayModeModalinFavorite(
                                        context,
                                        provider,
                                      );
                                    },
                                  ),

                                  const SizedBox(width: 8),

                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: themeProvider.primaryColor,
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.play_arrow,
                                        color: themeProvider.darkGreyColor,
                                      ),
                                      onPressed: () {
                                        final player = context
                                            .read<MusicPlayerProvider>();

                                        if (filteredSongs.isNotEmpty) {
                                          player.updatePlaylist(filteredSongs);
                                          player.playSong(filteredSongs.first);
                                        }
                                      },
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

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              onChanged: filterSongs,
                              decoration: InputDecoration(
                                hintText: "Tìm trong mục Bài hát đã thích",
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: themeProvider.textPrimary,
                                ),
                                hintStyle: TextStyle(
                                  color: themeProvider.textPrimary,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              style: TextStyle(
                                color: themeProvider.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          PopupMenuButton<String>(
                            color: Colors.black87,
                            icon: Icon(
                              Icons.sort,
                              color: themeProvider.primaryColor,
                            ),
                            onSelected: sortSongs,
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: "Tên bài hát",
                                child: Text("Tên bài hát"),
                              ),
                              const PopupMenuItem(
                                value: "Ca sĩ",
                                child: Text("Ca sĩ"),
                              ),
                              const PopupMenuItem(
                                value: "Ngày thêm",
                                child: Text("Ngày thêm"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// Danh sách bài hát
                  filteredSongs.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              "Không có bài hát nào.",
                              style: TextStyle(
                                color: themeProvider.textPrimary,
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final song = filteredSongs[index];
                            final isCurrentSong =
                                musicProvider.currentSong?.id == song.id;
                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  song.songImgUrl,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              title: Text(
                                song.songName,
                                style: TextStyle(
                                  fontWeight: isCurrentSong
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isCurrentSong
                                      ? themeProvider.primaryColor
                                      : themeProvider.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                song.author,
                                style: const TextStyle(color: Colors.white70),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Colors.white70,
                                ),
                                onPressed: () => showSongOptions(context, song),
                              ),
                              onTap: () {
                                final player = context
                                    .read<MusicPlayerProvider>();
                                player.updatePlaylist(filteredSongs);
                                player.playSong(filteredSongs[index]);
                              },
                            );
                          }, childCount: filteredSongs.length),
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
