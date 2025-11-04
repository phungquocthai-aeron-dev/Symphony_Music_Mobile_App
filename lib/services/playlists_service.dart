import '../models/playlist.dart';
import '../utils/pocketbase_client.dart';

class PlaylistsService {
  Future<List<Playlist>> fetchPlaylists() async {
    final List<Playlist> playlists = [];
    try {
      final pb = await getPocketbaseInstance();
      final records = await pb.collection('playlists').getFullList();

      for (final record in records) {
        playlists.add(Playlist.fromJson(record.toJson()));
      }

      return playlists;
    } catch (error) {
      print('Error fetching playlists: $error');
      return playlists;
    }
  }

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
}
