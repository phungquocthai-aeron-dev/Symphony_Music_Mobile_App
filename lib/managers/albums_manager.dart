import 'package:flutter/foundation.dart';
import '../../models/album.dart';
import '../services/albums_service.dart';

class AlbumsManager with ChangeNotifier {
  final AlbumsService _albumsService = AlbumsService();
  List<Album> _albums = [];

  List<Album> get albums => [..._albums];

  int get albumCount => _albums.length;

  Future<void> fetchAlbums({bool filteredByUser = false}) async {
    _albums = await _albumsService.fetchAlbums(filteredByUser: filteredByUser);
    notifyListeners();
  }

  Future<void> addAlbum(Album album) async {
    final newAlbum = await _albumsService.addAlbum(album);
    if (newAlbum != null) {
      _albums.add(newAlbum);
      notifyListeners();
    }
  }

  Future<void> updateAlbum(Album album) async {
    final index = _albums.indexWhere((a) => a.id == album.id);
    if (index >= 0) {
      final updatedAlbum = await _albumsService.updateAlbum(album);
      if (updatedAlbum != null) {
        _albums[index] = updatedAlbum;
        notifyListeners();
      }
    }
  }

  Future<void> deleteAlbum(String id) async {
    final index = _albums.indexWhere((a) => a.id == id);
    if (index >= 0 && await _albumsService.deleteAlbum(id)) {
      _albums.removeAt(index);
      notifyListeners();
    }
  }

  Album? findById(String id) {
    try {
      return _albums.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Album> findBySingerId(String singerId) {
    return _albums.where((a) => a.singerId == singerId).toList();
  }

  List<Album> findAlbumsByName(String albumName) {
    return _albums.where((album) {
      return album.albumName.toLowerCase().contains(albumName.toLowerCase());
    }).toList();
  }

  Future<bool> updateActive(String id, bool active) async {
    final success = await _albumsService.updateActive(id, active);
    if (success) {
      final index = _albums.indexWhere((a) => a.id == id);
      if (index >= 0) {
        _albums[index] = _albums[index].copyWith(isActive: active);
        notifyListeners();
      }
    }
    return success;
  }
}
