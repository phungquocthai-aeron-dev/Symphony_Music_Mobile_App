import 'package:flutter/foundation.dart';
import '../../models/song.dart';
import '../services/songs_service.dart';

class SongsManager with ChangeNotifier {
  final SongsService _songsService = SongsService();
  List<Song> _songs = [];

  List<Song> get songs => [..._songs];

  int get songCount => _songs.length;

  Future<void> fetchSongs({bool filteredByUser = false}) async {
    _songs = await _songsService.fetchSongs(filteredByUser: filteredByUser);
    notifyListeners();
  }

  Future<void> addSong(Song song) async {
    final newSong = await _songsService.addSong(song);
    if (newSong != null) {
      _songs.add(newSong);
      notifyListeners();
    }
  }

  Future<void> updateSong(Song song) async {
    final index = _songs.indexWhere((s) => s.id == song.id);
    if (index >= 0) {
      final updatedSong = await _songsService.updateSong(song);
      if (updatedSong != null) {
        _songs[index] = updatedSong;
        notifyListeners();
      }
    }
  }

  Future<void> deleteSong(String id) async {
    final index = _songs.indexWhere((s) => s.id == id);
    if (index >= 0 && await _songsService.deleteSong(id)) {
      _songs.removeAt(index);
      notifyListeners();
    }
  }

  Song? findById(String id) {
    try {
      return _songs.firstWhere((song) => song.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Song> findSongsByIds(List<int> songIds) {
    return _songs.where((song) => songIds.contains(song.id)).toList();
  }

  List<Song> findBySingerId(int singerId) {
    return _songs.where((song) => song.singerIds.contains(singerId)).toList();
  }

  List<Song> getFavoriteSongs() {
    return [];
  }

  List<Song> findSongsByName(String songName) {
    return _songs.where((song) {
      return song.songName.toLowerCase().contains(songName.toLowerCase());
    }).toList();
  }

  List<Song> findSongsByCategoryIds(List<int> categoryIds) {
    return _songs.where((song) {
      return song.categoryIds.any((id) => categoryIds.contains(id));
    }).toList();
  }

  List<Song> getActiveSongs() {
    return _songs.where((s) => s.isActive).toList();
  }

  List<Song> getTopSongs(int top) {
    final sortedSongs = getActiveSongs();
    sortedSongs.sort((a, b) => b.totalListens.compareTo(a.totalListens));
    return sortedSongs.take(top).toList();
  }

  // Lấy cái bài hát mới nhất
  List<Song> getNewSongs(int quantity) {
    final sortedSongs = [..._songs];
    sortedSongs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sortedSongs.take(quantity).toList();
  }

  // Tìm kiếm bài hát theo tên hoặc ca sĩ
  List<Song> filterSongsByNameOrSinger(String keyword) {
    final songFilters = getActiveSongs();

    if (keyword.isEmpty) return songFilters;
    final lower = keyword.toLowerCase().trim();

    return songFilters
        .where(
          (s) =>
              s.songName.toLowerCase().contains(lower) ||
              s.author.toLowerCase().contains(lower),
        )
        .toList();
  }

  List<Song> fetchFavoriteSongs(String userId) {
    return [];
  }
}
