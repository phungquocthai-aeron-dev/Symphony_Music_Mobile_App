import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/core/constants.dart';
import 'package:symphony_music_app/features/lyric/lyric.dart';
import '../providers/music_player_provider.dart';

class MusicControlBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, child) {
        final song = musicProvider.currentSong;

        // Hông có bài hát thì hông hiển thị
        if (song == null) {
          return SizedBox.shrink();
        }

        return SafeArea(
          top: false,
          child: Container(
            height: 60,
            margin: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            padding: EdgeInsets.all(0),
            decoration: BoxDecoration(
              color: AppColors.darkGreyColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Thông tin bài hát và điều khiển
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 10,
                      top: 4,
                      right: 10,
                      bottom: 0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Album art
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: song.songImg.isNotEmpty
                                ? DecorationImage(
                                    image: AssetImage(song.songImg),
                                    fit: BoxFit.cover,
                                    onError: (_, __) {},
                                  )
                                : null,
                            color: Colors.grey[300],
                          ),
                          child: song.songImg.isEmpty
                              ? Icon(Icons.music_note, color: Colors.grey[600])
                              : null,
                        ),
                        SizedBox(width: 12),

                        // Thông tin bài hát
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                song.songName,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                song.author,
                                style: TextStyle(
                                  color: AppColors.textDarkThemeColor,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        // Thời gian
                        // Text(
                        //   '${musicProvider.formatDuration(musicProvider.currentPosition)} / ${musicProvider.formatDuration(musicProvider.totalDuration)}',
                        //   style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                        // ),
                        // SizedBox(width: 8),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.lyrics_outlined, size: 25),
                              padding: const EdgeInsets.all(4),
                              color: AppColors.textDarkThemeColor,
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LyricScreen(),
                                  ),
                                );
                              },
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline_sharp,
                                size: 25,
                              ),
                              padding: const EdgeInsets.all(4),
                              color: AppColors.textDarkThemeColor,
                              onPressed: () {
                                _showAddOptions(context, song);
                              },
                            ),

                            IconButton(
                              icon: Icon(
                                musicProvider.isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                size: 25,
                              ),
                              onPressed: musicProvider.togglePlayPause,
                              padding: const EdgeInsets.all(4),
                              color: AppColors.textDarkThemeColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Thanh tiến trình
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primaryColor,
                    inactiveTrackColor: Colors.grey[500],
                    thumbColor: AppColors.primaryColor,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 0),
                    overlayShape: RoundSliderOverlayShape(overlayRadius: 12),
                    trackHeight: 2,
                  ),
                  child: Slider(
                    value: musicProvider.progress.clamp(0.0, 1.0),
                    padding: EdgeInsets.only(
                      left: 10,
                      top: 2,
                      right: 10,
                      bottom: 0,
                    ),
                    onChanged: (value) {
                      final duration = musicProvider.totalDuration;
                      final position = Duration(
                        milliseconds: (duration.inMilliseconds * value).round(),
                      );
                      musicProvider.seekTo(position);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddOptions(BuildContext context, song) {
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
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Gọi hàm thêm vào danh sách yêu thích
                  print('Đã thêm "${song.songName}" vào yêu thích');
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

  void _showPlaylistSelector(BuildContext context, song) {
    final playlists = [
      'Chill',
      'Lofi',
      'Remix',
      'Buổi tối',
      'Tập Gym siêu cháy',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkGreyColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
                print('Đã thêm "${song.songName}" vào playlist "$name"');
              },
            );
          },
        );
      },
    );
  }
}
