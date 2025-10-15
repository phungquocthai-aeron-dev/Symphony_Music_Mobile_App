import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/song.dart';
import 'dart:math';
import '../data/song_manager.dart';

enum PlayMode { nomarl, repeatOne, repeatAll, shuffle }

class MusicPlayerProvider extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Song? _currentSong;
  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  List<Song> _playlist = [];
  int _currentIndex = 0;
  bool _isShuffle = false;
  bool _isRepeat = false;
  bool _isLoading = false;
  // Getters
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  Duration get currentPosition => _currentPosition;
  Duration get totalDuration => _totalDuration;
  List<Song> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  bool get isShuffle => _isShuffle;
  bool get isRepeat => _isRepeat;
  double get progress => _totalDuration.inMilliseconds > 0
      ? _currentPosition.inMilliseconds / _totalDuration.inMilliseconds
      : 0.0;

  Stream<Duration> get positionStream => _audioPlayer.onPositionChanged;

  // Lấy bài hát thịnh hành (theo lượt nghe)
  List<Song> getTopSongs([int? limit]) {
    final sortedList = List<Song>.from(_playlist)
      ..sort((a, b) => b.totalListens.compareTo(a.totalListens));

    // Nếu có limit, cắt danh sách theo số lượng yêu cầu
    if (limit != null && limit > 0 && limit < sortedList.length) {
      return sortedList.take(limit).toList();
    }

    // Nếu không có limit, trả về toàn bộ danh sách
    return sortedList;
  }

  MusicPlayerProvider() {
    _initAudioPlayer();
    _loadDemoPlaylist();
  }

  DateTime _lastUpdate = DateTime.now();

  void _initAudioPlayer() {
    _audioPlayer.onPositionChanged.listen((Duration position) {
      _currentPosition = position;
      if (DateTime.now().difference(_lastUpdate) >
          const Duration(milliseconds: 700)) {
        _lastUpdate = DateTime.now();
        notifyListeners();
      }
    });

    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      final wasPlaying = _isPlaying;
      _isPlaying = state == PlayerState.playing;

      // CHỈ notify khi state thực sự thay đổi
      if (wasPlaying != _isPlaying) {
        notifyListeners();
      }
    });

    _audioPlayer.onDurationChanged.listen((Duration duration) {
      if (_totalDuration != duration) {
        _totalDuration = duration;
        notifyListeners();
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      switch (_playMode) {
        case PlayMode.repeatOne:
          _playCurrentSong();
          break;
        case PlayMode.repeatAll:
          nextSong();
          break;
        case PlayMode.shuffle:
          nextSong(isShuffle: true);
          break;
        case PlayMode.nomarl:
          if (_currentIndex < playlist.length - 1) {
            nextSong();
          }
          break;
      }
    });
  }

  void _loadDemoPlaylist() {
    _playlist = SongManager().songs;
  }

  // Cập nhật toàn bộ playlist mới
  // autoPlayFirst nếu true thì tự động phát bài đầu tiên trong playlist mới
  void updatePlaylist(List<Song> newPlaylist, {bool autoPlayFirst = false}) {
    _playlist = newPlaylist;
    _currentIndex = 0;
    _currentSong = _playlist.isNotEmpty ? _playlist[0] : null;
    notifyListeners();

    if (autoPlayFirst && _currentSong != null) {
      _playCurrentSong();
    }
  }

  Future<void> playSong(Song song) async {
    try {
      int index = _playlist.indexWhere((s) => s.songId == song.songId);

      if (index != -1) {
        _currentIndex = index;
      } else {
        _playlist.insert(0, song);
        _currentIndex = 0;
      }

      _currentSong = song;

      await _playCurrentSong();
      notifyListeners();
    } catch (e) {
      print('Error playing song: $e');
    }
  }

  Future<void> _playCurrentSong() async {
    if (_isLoading) return;
    _isLoading = true;

    try {
      if (_currentSong != null) {
        String audioPath = _currentSong!.path;
        await _audioPlayer.stop();

        if (audioPath.startsWith('http')) {
          await _audioPlayer.play(UrlSource(audioPath));
        } else if (audioPath.startsWith('assets/')) {
          String assetPath = audioPath.replaceFirst('assets/', '');
          if (_audioPlayer.state == PlayerState.stopped ||
              _audioPlayer.state == PlayerState.paused) {
            await _audioPlayer.play(AssetSource(assetPath));
          }
        } else {
          await _audioPlayer.play(DeviceFileSource(audioPath));
        }
      }
    } finally {
      _isLoading = false;
    }
  }

  Future<void> togglePlayPause() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        if (_currentSong != null) {
          await _audioPlayer.resume();
        }
      }
    } catch (e) {
      print('Error toggle play/pause: $e');
    }
  }

  Future<void> nextSong({bool isShuffle = false}) async {
    if (_playlist.isEmpty) return;

    //Fix logic shuffle
    if (isShuffle || _playMode == PlayMode.shuffle) {
      final random = Random();
      int newIndex;
      do {
        newIndex = random.nextInt(_playlist.length);
      } while (newIndex == _currentIndex && _playlist.length > 1);
      _currentIndex = newIndex;
    } else {
      _currentIndex = (_currentIndex + 1) % _playlist.length;
    }

    _currentSong = _playlist[_currentIndex];
    notifyListeners();
    await _playCurrentSong();
  }

  Future<void> previousSong() async {
    if (_playlist.isEmpty) return;

    _currentIndex = (_currentIndex - 1) < 0
        ? _playlist.length - 1
        : _currentIndex - 1;

    _currentSong = _playlist[_currentIndex];
    //add
    notifyListeners();
    await _playCurrentSong();
  }

  Future<void> seekTo(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    _isRepeat = !_isRepeat;
    notifyListeners();
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  //Add icon PlayMode
  IconData get PlayModeIcon {
    switch (_playMode) {
      case PlayMode.repeatOne:
        return Icons.repeat_one;
      case PlayMode.repeatAll:
        return Icons.repeat;
      case PlayMode.shuffle:
        return Icons.shuffle;
      case PlayMode.nomarl:
        return Icons.play_arrow;
    }
  }

  //Add color PlayMode
  Color get playModeColor {
    if (_playMode == PlayMode.nomarl) {
      return Colors.greenAccent;
    } else {
      return Colors.greenAccent;
    }
  }

  //Add PlayMode
  PlayMode _playMode = PlayMode.nomarl;
  PlayMode get playMode => _playMode;

  void SetPlayMode(PlayMode mode) {
    _playMode = mode;
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
