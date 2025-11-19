import 'package:symphony_music_app/services/songs_service.dart';
import '../models/playlist.dart';
import '../utils/pocketbase_client.dart';

class PlaylistsService {
  /// Lấy danh sách playlist theo userId
  Future<List<Playlist>> fetchPlaylists(String userId) async {
    final List<Playlist> playlists = [];
    try {
      final pb = await getPocketbaseInstance();

      final records = await pb
          .collection('playlists')
          .getFullList(
            filter: 'userId = "$userId"', // chỉ lấy playlist của user
          );

      for (final record in records) {
        playlists.add(Playlist.fromJson(record.toJson()));
      }

      return playlists;
    } catch (error) {
      print('Error fetching playlists: $error');
      return playlists;
    }
  }

  /// Thêm playlist mới
  Future<Playlist?> addPlaylist(Playlist playlist) async {
    try {
      final pb = await getPocketbaseInstance();
      final record = await pb
          .collection('playlists')
          .create(body: playlist.toJson());
      return Playlist.fromJson(record.toJson());
    } catch (error) {
      print('Error adding playlist: $error');
      return null;
    }
  }

  /// Cập nhật playlist
  Future<Playlist?> updatePlaylist(Playlist playlist) async {
    try {
      final pb = await getPocketbaseInstance();
      final record = await pb
          .collection('playlists')
          .update(playlist.id!, body: playlist.toJson());
      return Playlist.fromJson(record.toJson());
    } catch (error) {
      print('Error updating playlist: $error');
      return null;
    }
  }

  /// Xóa playlist
  Future<bool> deletePlaylist(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      await pb.collection('playlists').delete(id);
      return true;
    } catch (error) {
      print('Error deleting playlist: $error');
      return false;
    }
  }

  /// Lấy playlist kèm danh sách bài hát
  Future<List<Playlist>> fetchPlaylistsWithSongs(String userId) async {
    final playlists = await fetchPlaylists(userId);
    for (var playlist in playlists) {
      final songs = await SongsService().fetchSongsByIds(playlist.songIds);
      playlist.songs = songs;
    }
    return playlists;
  }
}
