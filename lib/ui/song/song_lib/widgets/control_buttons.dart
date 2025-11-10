import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/ui/song/song.dart';

class ControlButtons extends StatelessWidget {
  const ControlButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, child) {
        final isSongLoaded = musicProvider.currentSong != null;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(
                musicProvider.playModeIcon,
                color: musicProvider.playModeColor,
              ),
              onPressed: () {
                showPlayModeModal(context, musicProvider);
              },
            ),

            const SizedBox(width: 10),

            IconButton(
              icon: const Icon(
                Icons.skip_previous,
                color: Colors.white,
                size: 40,
              ),
              onPressed: isSongLoaded ? musicProvider.previousSong : null,
            ),
            const SizedBox(width: 10),

            IconButton(
              icon: Icon(
                musicProvider.isPlaying
                    ? Icons.pause_circle
                    : Icons.play_circle,
                color: Colors.white,
                size: 70,
              ),
              onPressed: isSongLoaded ? musicProvider.togglePlayPause : null,
            ),
            const SizedBox(width: 10),

            IconButton(
              icon: const Icon(Icons.skip_next, color: Colors.white, size: 40),
              onPressed: isSongLoaded ? musicProvider.nextSong : null,
            ),
            const SizedBox(width: 10),
            /*
            IconButton(
              icon: Icon(
                Icons.lock_clock,
                color: musicProvider.isPlaying ? Colors.greenAccent : Colors.white,
              ),
              // Lỗi cú pháp: musicProvider.playSong. (Hàm playSong cần một đối số Song)
              onPressed: () {
                // Thêm chức năng khác ở đây, ví dụ: toggle Repeat All
              },
            ),
            */
            IconButton(
              icon: Icon(Icons.queue_music, color: Colors.white),
              onPressed: () {},
            ),
          ],
        );
      },
    );
  }

  PlayMode _getNextPlayMode(PlayMode currentMode) {
    switch (currentMode) {
      case PlayMode.normal:
        return PlayMode.repeatAll;
      case PlayMode.repeatAll:
        return PlayMode.repeatOne;
      case PlayMode.repeatOne:
        return PlayMode.shuffle;
      case PlayMode.shuffle:
        return PlayMode.normal;
    }
  }
}
