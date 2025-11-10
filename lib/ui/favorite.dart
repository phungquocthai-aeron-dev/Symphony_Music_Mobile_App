import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/models/user.dart';
import '../../models/song.dart';
import '../../providers/music_player_provider.dart';
import '../../services/favorites_service.dart';
import '../../services/auth_service.dart';

class FavoriteSongsScreen extends StatefulWidget {
  const FavoriteSongsScreen({Key? key}) : super(key: key);

  @override
  State<FavoriteSongsScreen> createState() => _FavoriteSongsScreenState();
}

class _FavoriteSongsScreenState extends State<FavoriteSongsScreen> {
  final FavoritesService _favoritesService = FavoritesService();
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
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final user = await AuthService().getFirstUser();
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
                    song.id,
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
              ListTile(
                leading: const Icon(Icons.playlist_add, color: Colors.white),
                title: const Text(
                  "Thêm vào playlist",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // thêm modal chọn playlist
                },
              ),
            ],
          ),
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
    final player = Provider.of<MusicPlayerProvider>(context, listen: false);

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
          color: Colors.greenAccent,
          child: CustomScrollView(
            slivers: [
              /// AppBar
              SliverAppBar(
                pinned: true,
                expandedHeight: 200,
                backgroundColor: const Color(0xFF1E3163),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0D47A1), Colors.black],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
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
                          const Text(
                            "Bài hát đã thích",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${favoriteSongs.length} bài hát",
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.shuffle,
                                  color: Colors.white,
                                ),
                                onPressed: () {},
                              ),
                              const SizedBox(width: 8),
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: Colors.greenAccent,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.play_arrow,
                                    color: Colors.black,
                                  ),
                                  onPressed: () {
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
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Colors.white70,
                            ),
                            hintStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 10),
                      PopupMenuButton<String>(
                        color: Colors.black87,
                        icon: const Icon(Icons.sort, color: Colors.white),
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
                  ? const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          "Không có bài hát nào.",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final song = filteredSongs[index];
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
                            style: const TextStyle(color: Colors.white),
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
                            player.updatePlaylist(filteredSongs);
                            player.playSong(song);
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
