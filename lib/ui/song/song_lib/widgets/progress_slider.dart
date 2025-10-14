import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';

class ProgressSlider extends StatelessWidget {
  const ProgressSlider({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, child) {
        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.5,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              ),
              child: Slider(
                value: musicProvider.progress,
                onChanged: (value) {
                  final newPosition = Duration(
                    milliseconds:
                        (value * musicProvider.totalDuration.inMilliseconds)
                            .toInt(),
                  );
                  musicProvider.seekTo(newPosition);
                },
                min: 0,
                max: 1,
                activeColor: Colors.white,
                inactiveColor: Colors.grey.shade700,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    musicProvider.formatDuration(musicProvider.currentPosition),
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Text(
                    musicProvider.formatDuration(musicProvider.totalDuration),
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
