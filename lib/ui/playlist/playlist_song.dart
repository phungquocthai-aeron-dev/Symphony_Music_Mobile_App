import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import '../../models/playlist.dart';
import '../../models/song.dart';
import '../../providers/music_player_provider.dart';
import '../../providers/playlist_song_provider.dart';
import '../../managers/singers_manager.dart';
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
  ThemeProvider get theme => context.watch<ThemeProvider>();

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
                context
                    .read<SingersManager>()
                    .findByIds(s.singerIds)
                    .map((s) => s.stageName)
                    .join(', ')
                    .toLowerCase()
                    .contains(searchQuery.toLowerCase()),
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
      final singersManager = context.read<SingersManager>();
      filteredSongs = playlistSongs.where((song) {
        final singerNames = singersManager
            .findByIds(song.singerIds)
            .map((s) => s.stageName)
            .join(', ');
        return song.songName.toLowerCase().contains(query.toLowerCase()) ||
            singerNames.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
    _sortSongs(sortType);
  }

  void _sortSongs(String type) {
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
              Divider(color: theme.lightGreyColor),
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
            "Không thể tải danh sách bài hát.",
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            backgroundColor: const Color(0xFF1E3163),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: theme.backgroundGradient),
                child: Padding(
                  padding: const EdgeInsets.only(top: 60, left: 16, right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.playlist.playlistName,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${playlistSongs.length} bài hát",
                        style: TextStyle(color: theme.textPrimary),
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
                            backgroundColor: theme.primaryColor,
                            child: IconButton(
                              icon: Icon(
                                Icons.play_arrow,
                                color: theme.blackColor,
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
                style: TextStyle(color: theme.textPrimary),
                decoration: InputDecoration(
                  hintText: "Tìm kiếm bài hát hoặc ca sĩ",
                  hintStyle: TextStyle(color: theme.textPrimary),
                  prefixIcon: Icon(Icons.search, color: theme.whiteColor),
                  filled: true,
                  fillColor: theme.darkGreyColor,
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
                    final isCurrentSong =
                        musicProvider.currentSong?.id == song.id;
                    final singerNames = singersManager
                        .findByIds(song.singerIds)
                        .map((s) => s.stageName)
                        .join(', ');

                    return Card(
                      color: theme.darkGreyColor,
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
                          style: TextStyle(
                            fontWeight: isCurrentSong
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isCurrentSong
                                ? theme.primaryColor
                                : theme.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          singerNames,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.more_vert, color: theme.whiteColor),
                          onPressed: () => showSongOptions(context, song),
                        ),
                        onTap: () {
                          musicProvider.updatePlaylist(filteredSongs);
                          musicProvider.playSong(song);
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
