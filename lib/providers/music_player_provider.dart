import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:symphony_music_app/utils/pocketbase_client.dart';
import '../models/song.dart';
import 'dart:math';
import '../managers/songs_manager.dart';
import '../services/favorites_service.dart';

enum PlayMode { normal, repeatOne, repeatAll, shuffle }

class MusicPlayerProvider extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final SongsManager songsManger = SongsManager();
  final _favoritesService = FavoritesService();

  bool _hasCountedListen = false;
  Song? _currentSong;
  bool _isPlaying = false;
  bool _isCurrentFavorite = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  List<Song> _playlist = [];
  int _currentIndex = 0;
  bool _isLoading = false;

  PlayMode _playMode = PlayMode.normal;

  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  Duration get currentPosition => _currentPosition;
  Duration get totalDuration => _totalDuration;
  List<Song> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  PlayMode get playMode => _playMode;

  double get progress => _totalDuration.inMilliseconds > 0
      ? _currentPosition.inMilliseconds / _totalDuration.inMilliseconds
      : 0.0;

  Stream<Duration> get positionStream => _audioPlayer.onPositionChanged;

  MusicPlayerProvider() {
    _initAudioPlayer();
    _loadSongsFromManager();
  }

  DateTime _lastUpdate = DateTime.now();

  void _initAudioPlayer() {
    _audioPlayer.onPositionChanged.listen((Duration position) async {
      _currentPosition = position;

      if (!_hasCountedListen &&
          _currentSong != null &&
          position.inSeconds >= 5) {
        _hasCountedListen = true;

        final oldSong = _currentSong!;
        final newTotal = oldSong.totalListens + 1;

        final updatedSong = oldSong.copyWith(totalListens: newTotal);

        await songsManger.updateSong(updatedSong);

        _currentSong = updatedSong;

        final playlistIndex = _playlist.indexWhere(
          (s) => s.id == updatedSong.id,
        );
        if (playlistIndex != -1) {
          _playlist[playlistIndex] = updatedSong;
        }
      }

      if (DateTime.now().difference(_lastUpdate) >
          const Duration(milliseconds: 500)) {
        _lastUpdate = DateTime.now();
        notifyListeners();
      }
    });

    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      final wasPlaying = _isPlaying;
      _isPlaying = state == PlayerState.playing;
      if (wasPlaying != _isPlaying) notifyListeners();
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
        case PlayMode.normal:
          if (_currentIndex < playlist.length - 1) {
            nextSong();
          }
          break;
      }
    });
  }

  Future<void> _loadSongsFromManager() async {
    await songsManger.fetchSongs();
    _playlist = songsManger.songs;
    notifyListeners();
  }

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
      _hasCountedListen = false;

      int index = _playlist.indexWhere((s) => s.id == song.id);

      if (index != -1) {
        _currentIndex = index;
      } else {
        _playlist.insert(0, song);
        _currentIndex = 0;
      }

      _currentSong = song;

      await _playCurrentSong();
      await _checkFavoriteStatus();
      notifyListeners();
    } catch (e) {
      print('Error playing song: $e');
    }
  }

  Future<void> _playCurrentSong() async {
    if (_isLoading) return;
    _isLoading = true;
    _hasCountedListen = false;

    try {
      if (_currentSong != null && _currentSong!.songFileUrl.isNotEmpty) {
        String audioUrl = _currentSong!.songFileUrl;

        if (!audioUrl.startsWith("http")) {
          final pb = await getPocketbaseInstance();
          audioUrl =
              "${pb.baseUrl}/api/files/songs/${_currentSong!.id}/${_currentSong!.songFileUrl}";
        }

        print('🔊 Đang phát URL: $audioUrl');

        await _audioPlayer.stop();
        await _audioPlayer.play(UrlSource(audioUrl));
      }
    } catch (e) {
      print('Error playing song: $e');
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

  Future<void> toggleFavorite() async {
    if (_userId == null || _currentSong == null) return;

    if (_isCurrentFavorite) {
      await _favoritesService.removeFavorite(_userId!, _currentSong!.id!);
      _isCurrentFavorite = false;
    } else {
      await _favoritesService.addFavorite(_userId!, _currentSong!.id!);
      _isCurrentFavorite = true;
    }

    notifyListeners();
  }

  Future<void> removeFavorite(String userId, String songId) async {
    final pb = await getPocketbaseInstance();
    final records = await pb
        .collection('favorites')
        .getList(filter: 'user="$userId" && song="$songId"');

    if (records.items.isNotEmpty) {
      await pb.collection('favorites').delete(records.items.first.id);
    }
  }

  Future<void> nextSong({bool isShuffle = false}) async {
    if (_playlist.isEmpty) return;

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
    await _checkFavoriteStatus();
    notifyListeners();
    await _playCurrentSong();
  }

  Future<void> previousSong() async {
    if (_playlist.isEmpty) return;

    _currentIndex = (_currentIndex - 1) < 0
        ? _playlist.length - 1
        : _currentIndex - 1;
    _currentSong = _playlist[_currentIndex];
    await _checkFavoriteStatus();
    notifyListeners();
    await _playCurrentSong();
  }

  Future<void> seekTo(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void setPlayMode(PlayMode mode) {
    _playMode = mode;
    notifyListeners();
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  IconData get playModeIcon {
    switch (_playMode) {
      case PlayMode.normal:
        return Icons.arrow_right_alt;
      case PlayMode.repeatOne:
        return Icons.repeat_one;
      case PlayMode.repeatAll:
        return Icons.repeat;
      case PlayMode.shuffle:
        return Icons.shuffle;
    }
  }

  Color get playModeColor {
    return _playMode == PlayMode.normal ? Colors.white : Colors.blueAccent;
  }

  void setUser(String userId) {
    _userId = userId;
  }

  findBySingerId(List<String> singerIds) {}
  bool get isCurrentFavorite => _isCurrentFavorite;

  get _userId => null;

  set _userId(String _userId) {}
  Future<void> _checkFavoriteStatus() async {
    if (_userId == null || _currentSong == null) {
      _isCurrentFavorite = false;
      return;
    }

    final favorites = await _favoritesService.fetchFavoritesByUser(_userId!);
    _isCurrentFavorite = favorites.any((fav) => fav.songId == _currentSong!.id);
    notifyListeners();
  }
}
