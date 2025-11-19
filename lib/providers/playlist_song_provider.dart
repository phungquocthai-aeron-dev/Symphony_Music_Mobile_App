import 'package:flutter/foundation.dart';
import '../models/playlist.dart';
import '../managers/playlists_manager.dart';
import '../models/song.dart';

extension PlaylistSongExtension on Playlist {
  Playlist copyWith({
    String? id,
    String? playlistName,
    DateTime? createdAt,
    List<String>? songIds,
    String? userId,
  }) {
    return Playlist(
      id: id ?? this.id,
      playlistName: playlistName ?? this.playlistName,
      createdAt: createdAt ?? this.createdAt,
      songIds: songIds ?? this.songIds,
      userId: userId ?? this.userId,
    );
  }
}

enum PlaylistSortOption { newest, oldest, nameAsc, nameDesc }

class PlaylistsProvider with ChangeNotifier {
  final PlaylistsManager _manager = PlaylistsManager();
  List<Playlist> _items = [];
  bool _isLoading = false;
  String _search = '';
  PlaylistSortOption _sortBy = PlaylistSortOption.newest;

  List<Playlist> get items => [..._filteredAndSorted];
  bool get isLoading => _isLoading;
  String get search => _search;
  PlaylistSortOption get sortBy => _sortBy;

  // --- Bộ lọc và sắp xếp ---
  List<Playlist> get _filteredAndSorted {
    var list = _items.where((p) {
      final q = _search.trim().toLowerCase();
      if (q.isEmpty) return true;
      return p.playlistName.toLowerCase().contains(q);
    }).toList();

    switch (_sortBy) {
      case PlaylistSortOption.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case PlaylistSortOption.oldest:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case PlaylistSortOption.nameAsc:
        list.sort((a, b) => a.playlistName.compareTo(b.playlistName));
        break;
      case PlaylistSortOption.nameDesc:
        list.sort((a, b) => b.playlistName.compareTo(a.playlistName));
        break;
    }
    return list;
  }

  // --- Lấy danh sách playlist từ Manager cho user hiện tại ---
  Future<void> fetchPlaylists(String userId) async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      await _manager.fetchPlaylists(userId);
      _items = _manager.playlists; // đồng bộ với manager
    } catch (e) {
      if (kDebugMode) print('Fetch playlists error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh(String userId) async => await fetchPlaylists(userId);

  void setSearch(String q) {
    _search = q;
    notifyListeners();
  }

  void setSort(PlaylistSortOption option) {
    _sortBy = option;
    notifyListeners();
  }

  // --- Thêm playlist ---
  Future<bool> addPlaylist(Playlist playlist) async {
    try {
      await _manager.addPlaylist(playlist);
      _items = _manager.playlists;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) print('Add playlist error: $e');
      return false;
    }
  }

  // --- Cập nhật playlist ---
  Future<bool> updatePlaylist(Playlist playlist) async {
    try {
      await _manager.updatePlaylist(playlist);
      _items = _manager.playlists;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) print('Update playlist error: $e');
      return false;
    }
  }

  // --- Xóa playlist ---
  Future<bool> deletePlaylist(String id) async {
    try {
      await _manager.deletePlaylist(id);
      _items = _manager.playlists;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) print('Delete playlist error: $e');
      return false;
    }
  }

  Playlist? findById(String id) {
    try {
      return _items.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> addSongToPlaylist(Playlist playlist, Song song) async {
    try {
      if (playlist.songIds.contains(song.id)) return false;

      final updatedSongIds = List<String>.from(playlist.songIds)..add(song.id!);

      final updatedPlaylist = playlist.copyWith(songIds: updatedSongIds);

      final result = await updatePlaylist(updatedPlaylist);
      return result;
    } catch (e) {
      if (kDebugMode) print('Add song to playlist error: $e');
      return false;
    }
  }
}
