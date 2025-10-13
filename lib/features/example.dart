import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/features/singer/singer_detail.dart';
import '../providers/music_player_provider.dart';
import 'package:symphony_music_app/core/constants.dart';
import '../data/singer_manager.dart';

class ExampleScreen extends StatefulWidget {
  @override
  State<ExampleScreen> createState() => _ExampleScreenState();
}

class _ExampleScreenState extends State<ExampleScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, child) {
        return Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Danh sách bài hát',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),

              SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: musicProvider.playlist.length,
                  itemBuilder: (context, index) {
                    final song = musicProvider.playlist[index];
                    final isCurrentSong =
                        musicProvider.currentSong?.songId == song.songId;

                    return ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: song.songImg.isNotEmpty
                              ? DecorationImage(
                                  image: AssetImage(song.songImg),
                                  fit: BoxFit.cover,
                                  onError: (_, __) {},
                                )
                              : null,
                          color: Colors.blue[100],
                        ),
                        child: song.songImg.isEmpty
                            ? Icon(
                                Icons.music_note,
                                color: AppColors.primaryColor,
                              )
                            : (isCurrentSong && musicProvider.isPlaying)
                            ? Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.volume_up,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                      title: GestureDetector(
                        onTap: () {
                          // Truyền song vào arguments
                          musicProvider.playSong(song);
                          Navigator.pushNamed(
                            context,
                            '/song',
                            arguments: song,
                          );
                        },
                        child: Text(
                          song.songName,
                          style: TextStyle(
                            fontWeight: isCurrentSong
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isCurrentSong
                                ? AppColors.primaryColor
                                : AppColors.textDarkThemeColor,
                          ),
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            children: _buildSingerLinks(
                              context,
                              song.singerIds,
                            ),
                          ),
                          Text(
                            '${song.totalListens} lượt nghe',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),

                      trailing: Icon(
                        isCurrentSong && musicProvider.isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      onTap: () {
                        if (isCurrentSong) {
                          musicProvider.togglePlayPause();
                        } else {
                          musicProvider.playSong(song);
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

List<Widget> _buildSingerLinks(BuildContext context, List<int> singerIds) {
  final singerManager = SingerManager();
  final List<Widget> widgets = [];

  for (int i = 0; i < singerIds.length; i++) {
    final singer = singerManager.findById(singerIds[i]);

    if (singer != null) {
      widgets.add(
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SingerDetailScreen(singerId: singer.singerId),
              ),
            );
          },
          child: Text(
            singer.stageName,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

      // Thêm dấu phẩy nếu chưa phải ca sĩ cuối cùng
      if (i < singerIds.length - 1) {
        widgets.add(
          const Text(
            ', ',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }
    }
  }

  return widgets;
}
