import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/playlist.dart';
import '../../models/song.dart';
import '../../providers/music_player_provider.dart';
import '../../providers/playlist_song_provider.dart';
import '../../services/songs_service.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/play_mode_modal.dart';
import '../../utils/pocketbase_client.dart';

class PlaylistSongsScreen extends StatefulWidget {
  final Playlist playlist;
  const PlaylistSongsScreen({Key? key, required this.playlist})
    : super(key: key);

  @override
  State<PlaylistSongsScreen> createState() => _PlaylistSongsScreenState();
}

class _PlaylistSongsScreenState extends State<PlaylistSongsScreen> {
  final SongsService _songsService = SongsService();
  List<Song> playlistSongs = [];
  List<Song> filteredSongs = [];
  bool isLoading = true;
  bool hasError = false;
  String searchQuery = "";
  String sortType = "Ngày thêm";

  @override
  void initState() {
    super.initState();
    _loadPlaylistSongs();
  }

  Future<void> _loadPlaylistSongs() async {
    try {
      final provider = context.read<PlaylistsProvider>();
      final playlist = provider.findById(widget.playlist.id!);
      if (playlist == null) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        return;
      }

      final songs = await _songsService.fetchSongsByIds(playlist.songIds);

      setState(() {
        playlistSongs = songs;
        filteredSongs = List.from(songs);
        isLoading = false;
      });
    } catch (e) {
      print('Error loading playlist songs: $e');
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> _refreshSongs() async {
    final provider = context.read<PlaylistsProvider>();
    final playlist = provider.findById(widget.playlist.id!);
    if (playlist == null) return;

    final songs = await _songsService.fetchSongsByIds(playlist.songIds);
    setState(() {
      playlistSongs = songs;
      filteredSongs = songs
          .where(
            (s) =>
                s.songName.toLowerCase().contains(searchQuery.toLowerCase()) ||
                s.author.toLowerCase().contains(searchQuery.toLowerCase()),
          )
          .toList();
      _sortSongs(sortType);
    });
  }

  Future<String> getSongFileUrl(Song song) async {
    if (song.songFileUrl.isNotEmpty && song.songFileUrl.startsWith("http")) {
      return song.songFileUrl;
    }
    if (song.id != null && song.songFileUrl.isNotEmpty) {
      final pb = await getPocketbaseInstance();
      return "${pb.baseUrl}/api/files/songs/${song.id}/${song.songFileUrl}";
    }
    return "";
  }

  Future<String> getSongImageUrl(Song song) async {
    if (song.songImgUrl.isNotEmpty && song.songImgUrl.startsWith("http")) {
      return song.songImgUrl;
    }
    if (song.id != null && song.songImgUrl.isNotEmpty) {
      final pb = await getPocketbaseInstance();
      return "${pb.baseUrl}/api/files/songs/${song.id}/${song.songImgUrl}";
    }
    return "";
  }

  void _filterSongs(String query) {
    setState(() {
      searchQuery = query;
      filteredSongs = playlistSongs
          .where(
            (song) =>
                song.songName.toLowerCase().contains(query.toLowerCase()) ||
                song.author.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
    _sortSongs(sortType);
  }

  void _sortSongs(String type) {
    setState(() {
      sortType = type;
      if (type == "Tên bài hát") {
        filteredSongs.sort((a, b) => a.songName.compareTo(b.songName));
      } else if (type == "Ca sĩ") {
        filteredSongs.sort((a, b) => a.author.compareTo(b.author));
      } else {
        filteredSongs.sort(
          (a, b) => widget.playlist.songIds
              .indexOf(a.id!)
              .compareTo(widget.playlist.songIds.indexOf(b.id!)),
        );
      }
    });
  }

  void showSongOptions(BuildContext context, Song song) {
    final provider = context.read<PlaylistsProvider>();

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
                leading: const Icon(Icons.delete, color: Colors.white),
                title: const Text("Xóa", style: TextStyle(color: Colors.white)),
                onTap: () async {
                  Navigator.pop(context);
                  final updatedPlaylist = widget.playlist.copyWith(
                    songIds: List.from(widget.playlist.songIds)
                      ..remove(song.id),
                  );
                  await provider.updatePlaylist(updatedPlaylist);
                  await _refreshSongs();
                },
              ),
              const Divider(color: Colors.white24),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.white),
                title: const Text(
                  "Chỉnh sửa",
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  print("Edit song: ${song.songName}");
                },
              ),
              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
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
            "Không thể tải danh sách bài hát.",
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: CustomScrollView(
        slivers: [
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
                  padding: const EdgeInsets.only(top: 60, left: 16, right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.playlist.playlistName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${playlistSongs.length} bài hát",
                        style: const TextStyle(color: Colors.white70),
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
                            backgroundColor: Colors.greenAccent,
                            child: IconButton(
                              icon: const Icon(
                                Icons.play_arrow,
                                color: Colors.black,
                              ),
                              onPressed: () {
                                if (filteredSongs.isNotEmpty) {
                                  musicProvider.updatePlaylist(filteredSongs);
                                  musicProvider.playSong(filteredSongs.first);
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
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: _filterSongs,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Tìm kiếm bài hát",
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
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
                    return Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: FutureBuilder<String>(
                            future: getSongImageUrl(song),
                            builder: (context, snapshot) {
                              final url = snapshot.data ?? "";
                              return Image.network(
                                url,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Image.asset(
                                  'assets/images/placeholder.png',
                                  width: 50,
                                  height: 50,
                                ),
                              );
                            },
                          ),
                        ),
                        title: Text(
                          song.songName,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          song.author,
                          style: const TextStyle(color: Colors.white54),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.more_vert,
                            color: Colors.white70,
                          ),
                          onPressed: () => showSongOptions(context, song),
                        ),
                        onTap: () {
                          final player = context.read<MusicPlayerProvider>();
                          player.updatePlaylist(filteredSongs);
                          player.playSong(song);
                        },
                      ),
                    );
                  }, childCount: filteredSongs.length),
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.greenAccent,
        onPressed: () {
          print("Thêm bài hát mới");
        },
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}
