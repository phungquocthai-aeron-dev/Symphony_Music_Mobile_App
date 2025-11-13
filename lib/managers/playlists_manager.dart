import 'package:flutter/foundation.dart';
import '../../models/playlist.dart';
import '../services/playlists_service.dart';

class PlaylistsManager with ChangeNotifier {
  final PlaylistsService _playlistsService = PlaylistsService();
  List<Playlist> _playlists = [];

  List<Playlist> get playlists => [..._playlists];
  int get playlistCount => _playlists.length;

  Future<void> fetchPlaylists() async {
    _playlists = await _playlistsService.fetchPlaylists();
    notifyListeners();
  }

  Future<void> addPlaylist(Playlist playlist) async {
    final newPlaylist = await _playlistsService.addPlaylist(playlist);
    if (newPlaylist != null) {
      _playlists.add(newPlaylist);
      notifyListeners();
    }
  }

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

  Future<void> deletePlaylist(String id) async {
    final index = _playlists.indexWhere((p) => p.id == id);
    if (index >= 0 && await _playlistsService.deletePlaylist(id)) {
      _playlists.removeAt(index);
      notifyListeners();
    }
  }

  Playlist? findById(String id) {
    try {
      return _playlists.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Playlist> findByUserId(int userId) {
    return _playlists.where((p) => p.userId == userId).toList();
  }

  List<Playlist> findBySongId(int songId) {
    return _playlists.where((p) => p.songIds.contains(songId)).toList();
  }
}
