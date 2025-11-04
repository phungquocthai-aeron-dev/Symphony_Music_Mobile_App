import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/music_player_provider.dart';
import 'package:symphony_music_app/core/constants.dart';
import '../managers/singers_manager.dart';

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
                        musicProvider.currentSong?.id == song.id;

                    return ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.blue[100],
                          image: song.songImgUrl.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(
                                    song.songImgUrl,
                                  ), // dùng URL từ PocketBase
                                  fit: BoxFit.cover,
                                  onError: (_, __) {},
                                )
                              : null,
                        ),
                        child: song.songImgUrl.isEmpty
                            ? Icon(
                                Icons.music_note,
                                color: AppColors.primaryColor,
                              )
                            : (isCurrentSong && musicProvider.isPlaying)
                            ? Center(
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
                          context.push('/song/${song.id}');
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

List<Widget> _buildSingerLinks(BuildContext context, List<String> singerIds) {
  final singerManager = SingersManager();
  final List<Widget> widgets = [];

  for (int i = 0; i < singerIds.length; i++) {
    final singer = singerManager.findById(singerIds[i]);
    if (singer == null) continue;

    widgets.add(
      GestureDetector(
        onTap: () {
          context.push('/singer/${singer.id}'); // id là String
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

  return widgets;
}
