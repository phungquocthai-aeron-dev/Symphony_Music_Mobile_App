import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:symphony_music_app/core/constants.dart';
import 'package:symphony_music_app/models/playlist.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/providers/playlist_song_provider.dart';
import 'package:symphony_music_app/services/auth_service.dart';
import 'package:symphony_music_app/services/favorites_service.dart';
import 'package:symphony_music_app/services/local_notifi.dart';
import '../providers/music_player_provider.dart';
import '../managers/singers_manager.dart';

class MusicControlBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Selector<MusicPlayerProvider, Song?>(
      selector: (_, provider) => provider.currentSong,
      builder: (context, song, _) {
        if (song == null) {
          return const SizedBox.shrink();
        }

        return SafeArea(
          top: false,
          child: Container(
            height: 60,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.darkGreyColor,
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
                const _ProgressSlider(),
              ],
            ),
          ),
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
          image:
              "https:10.0.2.2:8090/api/files/songs/$song.id/$song.songImgUrl"
                  .isNotEmpty
              ? DecorationImage(
                  image: NetworkImage(
                    "https:10.0.2.2:8090/api/files/songs/$song.id/$song.songImgUrl",
                  ),
                  fit: BoxFit.cover,
                )
              : null,
          color: Colors.grey[300],
        ),
        child:
            "https:10.0.2.2:8090/api/files/songs/$song.id/$song.songImgUrl"
                .isEmpty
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
    final singerManager = SingersManager();
    final singers = singerManager.findByIds(song.singerIds);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // --- Tên bài hát, nhấn để sang trang chi tiết ---
        GestureDetector(
          onTap: () => context.push('/song/${song.id}'),
          child: Text(
            song.songName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // --- Danh sách ca sĩ ---
        Wrap(
          spacing: 2,
          children: [
            for (int i = 0; i < singers.length; i++) ...[
              GestureDetector(
                onTap: () => context.push('/singer/${singers[i].id}'),
                child: Text(
                  singers[i].stageName,
                  style: const TextStyle(
                    color: AppColors.textDarkThemeColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (i < singers.length - 1)
                const Text(
                  ', ',
                  style: TextStyle(
                    color: AppColors.textDarkThemeColor,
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
    return Row(
      children: [
        // --- Nút mở lyric ---
        IconButton(
          icon: const Icon(Icons.lyrics_outlined, size: 25),
          color: AppColors.textDarkThemeColor,
          onPressed: () {
            context.push('/lyric');
          },
        ),

        // --- Nút thêm vào playlist / yêu thích ---
        IconButton(
          icon: const Icon(Icons.add_circle_outline_sharp, size: 25),
          color: AppColors.textDarkThemeColor,
          onPressed: () {
            _showAddOptions(context, song);
          },
        ),

        // --- Nút play / pause ---
        Selector<MusicPlayerProvider, bool>(
          selector: (_, provider) => provider.isPlaying,
          builder: (context, isPlaying, _) {
            return IconButton(
              icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow, size: 25),
              color: AppColors.textDarkThemeColor,
              onPressed: () {
                context.read<MusicPlayerProvider>().togglePlayPause();
              },
            );
          },
        ),
      ],
    );
  }

  void _showAddOptions(BuildContext context, Song song) async {
    final authService = AuthService();
    final favoritesService = FavoritesService();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkGreyColor,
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
                leading: const Icon(
                  Icons.favorite_border,
                  color: AppColors.primaryColor,
                ),
                title: const Text(
                  'Thêm vào yêu thích',
                  style: TextStyle(color: Colors.white),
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
                      // Đã có trong yêu thích -> thông báo
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Bài hát đã có trong yêu thích."),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    } else {
                      await favoritesService.addFavorite(user.id, song.id!);
                      await NotificationService.showFavoriteAddedNotification(
                        song,
                      );

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Đã thêm bài hát vào yêu thích."),
                          backgroundColor: Colors.green,
                        ),
                      );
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
                leading: const Icon(
                  Icons.playlist_add,
                  color: AppColors.primaryColor,
                ),
                title: const Text(
                  'Chọn playlist',
                  style: TextStyle(color: Colors.white),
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

    final selectedPlaylist = await showModalBottomSheet<Playlist>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkGreyColor,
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
}

class _ProgressSlider extends StatelessWidget {
  const _ProgressSlider();

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, _) {
        return StreamBuilder<Duration>(
          stream: musicProvider.positionStream,
          builder: (context, snapshot) {
            final position = snapshot.data ?? Duration.zero;
            final total = musicProvider.totalDuration;
            final progress = total.inMilliseconds == 0
                ? 0.0
                : position.inMilliseconds / total.inMilliseconds;

            return SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.primaryColor,
                inactiveTrackColor: Colors.grey[500],
                thumbColor: AppColors.primaryColor,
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
                onChanged: (value) {
                  final seekPos = Duration(
                    milliseconds: (total.inMilliseconds * value).round(),
                  );
                  musicProvider.seekTo(seekPos);
                },
              ),
            );
          },
        );
      },
    );
  }
}
