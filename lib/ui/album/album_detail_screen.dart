import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/models/album.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';

class AlbumDetailScreen extends StatefulWidget {
  final String albumId;

  const AlbumDetailScreen({Key? key, required this.albumId}) : super(key: key);

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  Album? album;
  List<Song> albumSongs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlbumData();
  }

  Future<void> _loadAlbumData() async {
    final albumsManager = context.read<AlbumsManager>();
    final songsManager = context.read<SongsManager>();

    if (albumsManager.albums.isEmpty) {
      await albumsManager.fetchAlbums();
    }

    if (songsManager.songs.isEmpty) {
      await songsManager.fetchSongs();
    }

    album = albumsManager.findById(widget.albumId);

    if (album != null) {
      albumSongs = songsManager.findSongsByIds(album!.songIds);
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (album == null) {
      return const Scaffold(body: Center(child: Text('Album không tồn tại')));
    }

    final musicProvider = context.watch<MusicPlayerProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(album!.albumName)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: album!.albumImgUrl.isNotEmpty
                  ? Image.network(
                      album!.albumImgUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: themeProvider.lightGreyColor,
                      child: const Icon(Icons.album, size: 100),
                    ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                album!.albumName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Ngày phát hành: ${album!.releaseDate.toLocal().toString().split(' ')[0]}",
                style: TextStyle(
                  fontSize: 14,
                  color: themeProvider.lightGreyColor,
                ),
              ),
            ),
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                album!.description,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ElevatedButton(
                onPressed: albumSongs.isEmpty
                    ? null
                    : () => musicProvider.updatePlaylist(
                        albumSongs,
                        autoPlayFirst: true,
                      ),
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(12),
                  backgroundColor: themeProvider.primaryColor,
                ),
                child: Icon(
                  Icons.play_arrow,
                  size: 32,
                  color: themeProvider.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 20),

            _buildAlbumSongsList(context, musicProvider, themeProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumSongsList(
    BuildContext context,
    MusicPlayerProvider musicProvider,
    ThemeProvider themeProvider,
  ) {
    if (albumSongs.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Album chưa có bài hát nào.',
          style: TextStyle(color: themeProvider.darkGreyColor),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Danh sách bài hát',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: albumSongs.length,
          itemBuilder: (context, index) {
            final song = albumSongs[index];
            final isCurrentSong = musicProvider.currentSong?.id == song.id;

            return ListTile(
              leading: GestureDetector(
                onTap: () {
                  // Nhấn vào ảnh play/pause bài hát
                  if (isCurrentSong) {
                    musicProvider.togglePlayPause();
                  } else {
                    musicProvider.playSong(song);
                  }
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: song.songImgUrl.isNotEmpty
                      ? Image.network(
                          song.songImgUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 50,
                          height: 50,
                          color: themeProvider.primaryColor,
                          child: const Icon(Icons.music_note),
                        ),
                ),
              ),
              title: GestureDetector(
                onTap: () {
                  // Nhấn vào tên bài hát thì vào trang chi tiết
                  musicProvider.playSong(song);
                  context.push('/song/${song.id}');
                },
                child: Text(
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
              ),
              subtitle: GestureDetector(
                onTap: () {
                  musicProvider.playSong(song);
                  context.push('/song/${song.id}');
                },
                child: Text(song.author),
              ),
              trailing: Icon(
                isCurrentSong && musicProvider.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow,
              ),
              // onTap: null, // loại bỏ tap mặc định cho toàn bộ ListTile
            );
          },
        ),
        SizedBox(height: 110),
      ],
    );
  }
}
