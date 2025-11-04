// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:symphony_music_app/providers/music_player_provider.dart';
// import 'package:symphony_music_app/ui/song/song_lib/widgets/play_mode_modal.dart';

// class ControlButtons extends StatelessWidget {
//   const ControlButtons({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<MusicPlayerProvider>(
//       builder: (context, musicProvider, child) {
//         return Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             IconButton(
//               icon: Icon(
//                 musicProvider.PlayModeIcon,
//                 color: musicProvider.playModeColor,
//               ),
//               onPressed: () {
//                 showPlayModeModal(context, musicProvider);
//               },
//             ),
//             const SizedBox(width: 10),
//             IconButton(
//               icon: const Icon(
//                 Icons.skip_previous,
//                 color: Colors.white,
//                 size: 40,
//               ),
//               onPressed: musicProvider.previousSong,
//             ),
//             const SizedBox(width: 10),
//             IconButton(
//               icon: Icon(
//                 musicProvider.isPlaying
//                     ? Icons.pause_circle
//                     : Icons.play_circle,
//                 color: Colors.white,
//                 size: 70,
//               ),
//               onPressed: musicProvider.togglePlayPause,
//             ),
//             const SizedBox(width: 10),
//             IconButton(
//               icon: const Icon(Icons.skip_next, color: Colors.white, size: 40),
//               onPressed: musicProvider.nextSong,
//             ),
//             const SizedBox(width: 10),
//             IconButton(
//               icon: Icon(
//                 Icons.lock_clock,
//                 color: musicProvider.isRepeat
//                     ? Colors.greenAccent
//                     : Colors.white,
//               ),
//               onPressed: musicProvider.toggleRepeat,
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
