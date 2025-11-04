// import 'package:flutter/material.dart';
// import '../services/audio_service.dart';

// class PlaybackProgressProvider extends ChangeNotifier {
//   final AudioService _audioService;
//   Duration _position = Duration.zero;
//   Duration _duration = Duration.zero;
//   DateTime _lastUpdate = DateTime.now();

//   PlaybackProgressProvider(this._audioService) {
//     _listenProgress();
//   }

//   Duration get position => _position;
//   Duration get duration => _duration;
//   double get progress => _duration.inMilliseconds > 0
//       ? _position.inMilliseconds / _duration.inMilliseconds
//       : 0.0;

//   void _listenProgress() {
//     final player = _audioService.audioPlayer;

//     player.onDurationChanged.listen((d) {
//       _duration = d;
//       notifyListeners();
//     });

//     player.onPositionChanged.listen((p) {
//       _position = p;
//       if (DateTime.now().difference(_lastUpdate) >
//           const Duration(milliseconds: 700)) {
//         _lastUpdate = DateTime.now();
//         notifyListeners();
//       }
//     });
//   }

//   Future<void> seekTo(Duration position) async {
//     await _audioService.audioPlayer.seek(position);
//   }
// }
