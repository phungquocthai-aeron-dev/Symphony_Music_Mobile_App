import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/models/user.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/providers/playlist_song_provider.dart';
import '../../services/favorites_service.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/play_mode_modal.dart';
import '../../models/playlist.dart';

class FavoriteSongsScreen extends StatefulWidget {
  const FavoriteSongsScreen({Key? key}) : super(key: key);

  @override
  State<FavoriteSongsScreen> createState() => _FavoriteSongsScreenState();
}

class _FavoriteSongsScreenState extends State<FavoriteSongsScreen> {
  final FavoritesService _favoritesService = FavoritesService();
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
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  void sortSongs(String type) {
    setState(() {
      sortType = type;
      final singersManager = context.read<SingersManager>();
      if (type == "Tên bài hát") {
        filteredSongs.sort((a, b) => a.songName.compareTo(b.songName));
      } else if (type == "Ca sĩ") {
        filteredSongs.sort((a, b) {
          final nameA = singersManager
              .findByIds(a.singerIds)
              .map((s) => s.stageName)
              .join(', ');
          final nameB = singersManager
              .findByIds(b.singerIds)
              .map((s) => s.stageName)
              .join(', ');
          return nameA.compareTo(nameB);
        });
      } else {
        filteredSongs = List.from(favoriteSongs);
      }
    });
  }

  void filterSongs(String query) {
    setState(() {
      searchQuery = query;
      final singersManager = context.read<SingersManager>();
      filteredSongs = favoriteSongs.where((song) {
        final singerNames = singersManager
            .findByIds(song.singerIds)
            .map((s) => s.stageName)
            .join(', ');
        return song.songName.toLowerCase().contains(query.toLowerCase()) ||
            singerNames.toLowerCase().contains(query.toLowerCase());
      }).toList();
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

  void _showPlaylistSelector(BuildContext context, Song song) async {
    final playlistsProvider = context.read<PlaylistsProvider>();
    final playlists = playlistsProvider.items;

    final selectedPlaylist = await showModalBottomSheet<Playlist>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black87,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Chọn playlist",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white24),
              Expanded(
                child: ListView.builder(
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final playlist = playlists[index];
                    return Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.queue_music,
                          color: Colors.greenAccent,
                        ),
                        title: Text(
                          playlist.playlistName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white70,
                          size: 16,
                        ),
                        onTap: () => Navigator.pop(context, playlist),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selectedPlaylist != null) {
      final success = await playlistsProvider.addSongToPlaylist(
        selectedPlaylist,
        song,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? "Đã thêm bài hát vào playlist."
                : "Bài hát đã có trong playlist.",
          ),
          backgroundColor: success ? Colors.green : Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = context.watch<MusicPlayerProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final singersManager = context.read<SingersManager>();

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

    return Scaffold(
      backgroundColor: Colors.black,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: RefreshIndicator(
          onRefresh: _loadFavorites,
          color: themeProvider.primaryColor,
          child: CustomScrollView(
            slivers: [
              // AppBar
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
                            style: TextStyle(color: themeProvider.textPrimary),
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
                                  showPlayModeModalinFavorite(
                                    context,
                                    musicProvider,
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
                                    if (filteredSongs.isNotEmpty) {
                                      musicProvider.updatePlaylist(
                                        filteredSongs,
                                      );
                                      musicProvider.playSong(
                                        filteredSongs.first,
                                      );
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

              // Search & Sort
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
                          style: TextStyle(color: themeProvider.textPrimary),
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
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: "Tên bài hát",
                            child: Text("Tên bài hát"),
                          ),
                          PopupMenuItem(value: "Ca sĩ", child: Text("Ca sĩ")),
                          PopupMenuItem(
                            value: "Ngày thêm",
                            child: Text("Ngày thêm"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // List of favorite songs
              filteredSongs.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          "Không có bài hát nào.",
                          style: TextStyle(color: themeProvider.textPrimary),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final song = filteredSongs[index];
                        final isCurrentSong =
                            musicProvider.currentSong?.id == song.id;
                        final singerNames = singersManager
                            .findByIds(song.singerIds)
                            .map((s) => s.stageName)
                            .join(', ');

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
                            singerNames,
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
                            musicProvider.updatePlaylist(filteredSongs);
                            musicProvider.playSong(song);
                          },
                        );
                      }, childCount: filteredSongs.length),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
