import 'package:flutter/foundation.dart';
import '../../models/playlist.dart';
import '../services/playlists_service.dart';

class PlaylistsManager with ChangeNotifier {
  final PlaylistsService _playlistsService = PlaylistsService();
  List<Playlist> _playlists = [];

  List<Playlist> get playlists => [..._playlists];
  int get playlistCount => _playlists.length;

  /// Lấy playlist của user
  Future<void> fetchPlaylists(String userId) async {
    try {
      _playlists = await _playlistsService.fetchPlaylists(userId);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Fetch playlists error: $e');
    }
  }

  /// Thêm playlist
  Future<void> addPlaylist(Playlist playlist) async {
    final newPlaylist = await _playlistsService.addPlaylist(playlist);
    if (newPlaylist != null) {
      _playlists.add(newPlaylist);
      notifyListeners();
    }
  }

  /// Cập nhật playlist
  Future<void> updatePlaylist(Playlist playlist) async {
    final index = _playlists.indexWhere((p) => p.id == playlist.id);
    if (index >= 0) {
      final updatedPlaylist = await _playlistsService.updatePlaylist(playlist);
      if (updatedPlaylist != null) {
        _playlists[index] = updatedPlaylist;
        notifyListeners();
      }
    }
  }

  /// Xóa playlist
  Future<void> deletePlaylist(String id) async {
    final index = _playlists.indexWhere((p) => p.id == id);
    if (index >= 0 && await _playlistsService.deletePlaylist(id)) {
      _playlists.removeAt(index);
      notifyListeners();
    }
  }

  /// Tìm playlist theo id
  Playlist? findById(String id) {
    try {
      return _playlists.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Tìm playlist theo userId
  List<Playlist> findByUserId(String userId) {
    return _playlists.where((p) => p.userId == userId).toList();
  }

  /// Tìm playlist chứa bài hát
  List<Playlist> findBySongId(String songId) {
    return _playlists.where((p) => p.songIds.contains(songId)).toList();
  }
}
