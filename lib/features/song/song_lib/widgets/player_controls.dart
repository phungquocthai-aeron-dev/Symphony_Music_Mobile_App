import 'package:flutter/material.dart';
import 'package:symphony_music_app/features/song/song_lib/widgets/progress_slider.dart'; // New import
import 'package:symphony_music_app/features/song/song_lib/widgets/control_buttons.dart'; // New import

class PlayerControls extends StatelessWidget {
  const PlayerControls({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [ProgressSlider(), SizedBox(height: 20), ControlButtons()],
    );
  }
}
