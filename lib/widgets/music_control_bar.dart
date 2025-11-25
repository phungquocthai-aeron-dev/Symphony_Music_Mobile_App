import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:symphony_music_app/models/playlist.dart';

import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/providers/playlist_song_provider.dart';
import 'package:symphony_music_app/services/auth_service.dart';
import 'package:symphony_music_app/services/favorites_service.dart';
import 'package:symphony_music_app/services/local_notifi.dart';
import '../providers/music_player_provider.dart';
import '../providers/theme_provider.dart';
import '../managers/singers_manager.dart';

class MusicControlBar extends StatefulWidget {
  @override
  State<MusicControlBar> createState() => _MusicControlBarState();
}

class _MusicControlBarState extends State<MusicControlBar> {
  @override
  Widget build(BuildContext context) {
    return Selector<MusicPlayerProvider, Song?>(
      selector: (_, provider) => provider.currentSong,
      builder: (context, song, _) {
        if (song == null) {
          return const SizedBox.shrink();
        }

        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, _) {
            return SafeArea(
              top: false,
              child: Container(
                height: 60,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: themeProvider.darkGreyColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            _SongImage(song: song),
                            const SizedBox(width: 12),
                            Expanded(child: _SongInfo(song: song)),
                            _ControlButtons(song: song),
                          ],
                        ),
                      ),
                    ),
                    _ProgressSlider(),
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

class _SongImage extends StatelessWidget {
  final Song song;
  const _SongImage({required this.song});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/song/${song.id}'),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: song.songImgUrl.isNotEmpty
              ? DecorationImage(
                  image: NetworkImage(song.songImgUrl),
                  fit: BoxFit.cover,
                )
              : null,
          color: Colors.grey[300],
        ),
        child: song.songImgUrl.isEmpty
            ? Icon(Icons.music_note, color: Colors.grey[600])
            : null,
      ),
    );
  }
}

class _SongInfo extends StatelessWidget {
  final Song song;
  const _SongInfo({required this.song});

  @override
  Widget build(BuildContext context) {
    final singerManager = context.watch<SingersManager>();
    final singers = singerManager.findByIds(song.singerIds);
    final themeProvider = context.watch<ThemeProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => context.push('/song/${song.id}'),
          child: Text(
            song.songName,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: themeProvider.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Wrap(
          spacing: 2,
          children: [
            for (int i = 0; i < singers.length; i++) ...[
              GestureDetector(
                onTap: () => context.push('/singer/${singers[i].id}'),
                child: Text(
                  singers[i].stageName,
                  style: TextStyle(
                    color: themeProvider.textPrimary.withOpacity(0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (i < singers.length - 1)
                Text(
                  ', ',
                  style: TextStyle(
                    color: themeProvider.textPrimary.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ControlButtons extends StatelessWidget {
  final Song song;
  const _ControlButtons({required this.song});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final musicProvider = context.watch<MusicPlayerProvider>();

    // Kiểm tra xem bài hát đã sẵn sàng chưa
    final isReady =
        musicProvider.currentSong != null &&
        musicProvider.totalDuration.inMilliseconds > 0;

    return Row(
      children: [
        // --- Nút mở lyric ---
        IconButton(
          icon: const Icon(Icons.lyrics_outlined, size: 25),
          color: isReady
              ? themeProvider.textPrimary.withOpacity(0.7)
              : themeProvider.textPrimary.withOpacity(0.3),
          onPressed: isReady
              ? () {
                  context.push('/lyric');
                }
              : null,
        ),

        // --- Nút thêm vào playlist / yêu thích ---
        IconButton(
          icon: const Icon(Icons.add_circle_outline_sharp, size: 25),
          color: isReady
              ? themeProvider.textPrimary.withOpacity(0.7)
              : themeProvider.textPrimary.withOpacity(0.3),
          onPressed: isReady
              ? () {
                  _showAddOptions(context, song);
                }
              : null,
        ),

        // --- Nút play / pause ---
        Selector<MusicPlayerProvider, bool>(
          selector: (_, provider) => provider.isPlaying,
          builder: (context, isPlaying, _) {
            return IconButton(
              icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow, size: 25),
              color: isReady
                  ? themeProvider.textPrimary.withOpacity(0.7)
                  : themeProvider.textPrimary.withOpacity(0.3),
              onPressed: isReady
                  ? () {
                      context.read<MusicPlayerProvider>().togglePlayPause();
                    }
                  : null,
            );
          },
        ),
      ],
    );
  }

  void _showAddOptions(BuildContext context, Song song) async {
    final authService = AuthService();
    final favoritesService = FavoritesService();
    final themeProvider = context.read<ThemeProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: themeProvider.darkGreyColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.favorite_border,
                  color: themeProvider.primaryColor,
                ),
                title: Text(
                  'Thêm vào yêu thích',
                  style: TextStyle(color: themeProvider.textPrimary),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  // Lấy user test hoặc hiện tại
                  final user = await authService.getFirstUser();
                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Không tìm thấy user để thêm yêu thích."),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                    return;
                  }

                  try {
                    final favorites = await favoritesService
                        .fetchFavoritesByUser(user.id);
                    final isFav = favorites.any((f) => f.songId == song.id);

                    if (isFav) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Bài hát đã có trong yêu thích."),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    } else {
                      // Lấy danh sách ca sĩ từ manager
                      final singers = context.read<SingersManager>().findByIds(
                        song.singerIds,
                      );
                      final singerName = singers.isNotEmpty
                          ? singers.map((s) => s.stageName).join(', ')
                          : "Nghệ sĩ";

                      await favoritesService.addFavorite(user.id, song.id!);
                      // Gửi thông báo với tên ca sĩ
                      await NotificationService.showFavoriteAddedNotification(
                        song,
                        singerName,
                      );

                      // ScaffoldMessenger.of(context).showSnackBar(
                      //   const SnackBar(
                      //     content: Text("Đã thêm bài hát vào yêu thích."),
                      //     backgroundColor: Colors.green,
                      //   ),
                      // );
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Lỗi khi thêm yêu thích: $e"),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                },
              ),
              const Divider(color: Colors.grey),
              ListTile(
                leading: Icon(
                  Icons.playlist_add,
                  color: themeProvider.primaryColor,
                ),
                title: Text(
                  'Chọn playlist',
                  style: TextStyle(color: themeProvider.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showPlaylistSelector(context, song);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPlaylistSelector(BuildContext context, Song song) async {
    final playlistsProvider = context.read<PlaylistsProvider>();
    final playlists = playlistsProvider.items;
    final themeProvider = context.read<ThemeProvider>();

    final selectedPlaylist = await showModalBottomSheet<Playlist>(
      context: context,
      isScrollControlled: true,
      backgroundColor: themeProvider.darkGreyColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text(
      //       success
      //           ? "Đã thêm bài hát vào playlist."
      //           : "Bài hát đã có trong playlist.",
      //     ),
      //     backgroundColor: success ? Colors.green : Colors.redAccent,
      //   ),
      // );
    }
  }
}

class _ProgressSlider extends StatelessWidget {
  const _ProgressSlider();

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, _) {
        // Kiểm tra xem có dữ liệu hợp lệ không
        final total = musicProvider.totalDuration;
        final isReady = total.inMilliseconds > 0;

        return StreamBuilder<Duration>(
          stream: musicProvider.positionStream,
          builder: (context, snapshot) {
            final position = snapshot.data ?? Duration.zero;
            final progress = !isReady
                ? 0.0
                : position.inMilliseconds / total.inMilliseconds;

            return SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: themeProvider.primaryColor,
                inactiveTrackColor: Colors.grey[500],
                thumbColor: themeProvider.primaryColor,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 0),
                trackHeight: 2,
              ),
              child: Slider(
                value: progress.clamp(0.0, 1.0),
                padding: const EdgeInsets.only(
                  left: 10,
                  top: 2,
                  right: 10,
                  bottom: 0,
                ),
                // Vô hiệu hóa slider nếu bài hát chưa sẵn sàng
                onChanged: isReady
                    ? (value) {
                        final seekPos = Duration(
                          milliseconds: (total.inMilliseconds * value).round(),
                        );
                        musicProvider.seekTo(seekPos);
                      }
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}
