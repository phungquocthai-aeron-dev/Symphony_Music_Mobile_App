// import 'dart:math';
// import 'package:flutter/material.dart';
// import '../models/song.dart';
// import '../data/songs_manager.dart';
// import '../services/audio_service.dart';
// import 'package:audioplayers/audioplayers.dart';

// enum PlayMode { normal, repeatOne, repeatAll, shuffle }

// class PlaybackOptionsProvider extends ChangeNotifier {
//   final AudioService _audioService;
//   PlaybackOptionsProvider(this._audioService) {
//     _initListeners();
//     _loadDemoPlaylist();
//   }

//   // Trạng thái
//   List<Song> _playlist = [];
//   Song? _currentSong;
//   int _currentIndex = 0;
//   bool _isPlaying = true;
//   bool _isShuffle = false;
//   bool _isRepeat = false;
//   bool _isLoading = false;
//   PlayMode _playMode = PlayMode.normal;

//   // Getters
//   List<Song> get playlist => _playlist;
//   Song? get currentSong => _currentSong;
//   bool get isPlaying => _isPlaying;
//   PlayMode get playMode => _playMode;

//   void _initListeners() {
//     _audioService.audioPlayer.onPlayerStateChanged.listen((state) {
//       _isPlaying = state == PlayerState.playing;
//       notifyListeners();
//     });

//     _audioService.audioPlayer.onPlayerComplete.listen((_) {
//       switch (_playMode) {
//         case PlayMode.repeatOne:
//           _playCurrentSong();
//           break;
//         case PlayMode.repeatAll:
//         case PlayMode.shuffle:
//           nextSong(isShuffle: _playMode == PlayMode.shuffle);
//           break;
//         case PlayMode.normal:
//           if (_currentIndex < _playlist.length - 1) nextSong();
//           break;
//       }
//     });
//   }

//   void _loadDemoPlaylist() {
//     _playlist = SongManager().songs;
//   }

//   Future<void> playSong(Song song) async {
//     int index = _playlist.indexWhere((s) => s.songId == song.songId);
//     if (index != -1) {
//       _currentIndex = index;
//     } else {
//       _playlist.insert(0, song);
//       _currentIndex = 0;
//     }
//     _currentSong = song;
//     await _playCurrentSong();
//   }

//   Future<void> _playCurrentSong() async {
//     if (_isLoading || _currentSong == null) return;
//     _isLoading = true;

//     try {
//       final player = _audioService.audioPlayer;
//       await player.stop();

//       final path = _currentSong!.path;
//       if (path.startsWith('http')) {
//         await player.play(UrlSource(path));
//       } else if (path.startsWith('assets/')) {
//         await player.play(AssetSource(path.replaceFirst('assets/', '')));
//       } else {
//         await player.play(DeviceFileSource(path));
//       }
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }

//   Future<void> togglePlayPause() async {
//     final player = _audioService.audioPlayer;
//     if (_isPlaying) {
//       await player.pause();
//     } else {
//       if (_currentSong != null) await player.resume();
//     }
//   }

//   Future<void> nextSong({bool isShuffle = false}) async {
//     if (_playlist.isEmpty) return;
//     final random = Random();
//     if (isShuffle) {
//       int newIndex;
//       do {
//         newIndex = random.nextInt(_playlist.length);
//       } while (newIndex == _currentIndex && _playlist.length > 1);
//       _currentIndex = newIndex;
//     } else {
//       _currentIndex = (_currentIndex + 1) % _playlist.length;
//     }
//     _currentSong = _playlist[_currentIndex];
//     await _playCurrentSong();
//   }

//   Future<void> previousSong() async {
//     if (_playlist.isEmpty) return;
//     _currentIndex = (_currentIndex - 1) < 0
//         ? _playlist.length - 1
//         : _currentIndex - 1;
//     _currentSong = _playlist[_currentIndex];
//     await _playCurrentSong();
//   }

//   void setPlayMode(PlayMode mode) {
//     _playMode = mode;
//     notifyListeners();
//   }

//   void toggleShuffle() {
//     _isShuffle = !_isShuffle;
//     notifyListeners();
//   }

//   void toggleRepeat() {
//     _isRepeat = !_isRepeat;
//     notifyListeners();
//   }
// }
