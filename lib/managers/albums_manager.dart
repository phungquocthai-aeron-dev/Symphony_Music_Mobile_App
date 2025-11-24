import 'package:flutter/foundation.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/utils/pocketbase_client.dart';
import '../../models/album.dart';
import '../services/albums_service.dart';

class AlbumsManager with ChangeNotifier {
  final AlbumsService _albumsService = AlbumsService();
  List<Album> _albums = [];

  List<Album> get albums => [..._albums];

  int get albumCount => _albums.length;

  Future<void> fetchAlbums() async {
    final fetchedAlbums = await _albumsService.fetchAlbums();

    _albums = fetchedAlbums.where((a) => a.isActive == true).toList();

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

  // Tìm album đã kích hoạt theo tên
  List<Album> findAlbumsByNameActive(String albumName) {
    final lowerName = albumName.toLowerCase().trim();
    return _albums.where((album) {
      return album.albumName.toLowerCase().contains(lowerName) &&
          album.isActive == true;
    }).toList();
  }

  /// Lấy album nổi bật theo tổng lượt nghe của các bài hát trong album
  List<Album> getTopAlbumsByListens({
    required SongsManager songsManager,
    int? quantity,
  }) {
    // Lọc album active và tạo Map tra cứu nhanh theo ID
    final activeAlbums = _albums.where((a) => a.isActive).toList();
    final albumMap = {for (final album in activeAlbums) album.id: album};

    // Tạo Map tra cứu bài hát theo ID
    final songMap = {
      for (final song in songsManager.songs.where((s) => s.isActive))
        song.id: song,
    };

    // Tính tổng lượt nghe cho từng albumId
    final Map<String, int> albumListenCount = {};
    for (final album in activeAlbums) {
      if (album.id == null) continue;

      int totalListens = 0;
      for (final songId in album.songIds) {
        final song = songMap[songId];
        if (song != null && song.isActive) {
          totalListens += song.totalListens;
        }
      }

      if (totalListens > 0) {
        albumListenCount[album.id!] = totalListens;
      }
    }

    // Sắp xếp giảm dần theo lượt nghe
    final sortedEntries = albumListenCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Lấy top N
    final limit = quantity ?? sortedEntries.length;
    final topAlbumIds = sortedEntries.take(limit).map((e) => e.key).toList();

    // Trả về danh sách Album
    return topAlbumIds.map((id) => albumMap[id]!).toList();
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

  // Future<List<Album>> findAlbumsByOwnerSinger() async {
  //   final pb = await getPocketbaseInstance();
  //   final userId = pb.authStore.record?.id;

  //   if (userId == null) return [];

  //   final singerRecord = await pb
  //       .collection('singers')
  //       .getFirstListItem('userId="$userId"');

  //   final singerId = singerRecord.id;

  //   return _albums.where((album) => album.singerId == singerId).toList();
  // }

  Future<List<Album>> findAlbumsByOwnerSinger() async {
    try {
      final pb = await getPocketbaseInstance();
      final userId = pb.authStore.record?.id;

      if (userId == null) return [];

      final albums = await _albumsService.getOwnerAlbums(userId);

      return albums;
    } catch (e) {
      print('Error fetching owner albums from DB: $e');
      return [];
    }
  }
}
