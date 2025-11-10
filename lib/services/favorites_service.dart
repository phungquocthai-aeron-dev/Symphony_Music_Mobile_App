import '../models/favorite.dart';
import '../models/song.dart';
import '../services/songs_service.dart';
import '../utils/pocketbase_client.dart';

class FavoritesService {
  final SongsService _songsService = SongsService();

  Future<Favorite?> addFavorite(String userId, String songId) async {
    try {
      final pb = await getPocketbaseInstance();
      print('Trying to add favorite: user=${userId}, song=${songId}');
      final record = await pb
          .collection('favorites')
          .create(
            body: {
              'user_id': userId,
              'song_id': songId,
              'favorited_at': DateTime.now().toIso8601String(),
            },
          );
      print('Created record: ${record.id}');
      return Favorite.fromJson(record.toJson());
    } catch (e) {
      print('Error adding favorite: $e');
      return null;
    }
  }

  Future<bool> removeFavorite(String userId, String songId) async {
    try {
      final pb = await getPocketbaseInstance();
      final list = await pb
          .collection('favorites')
          .getFullList(filter: 'user_id="$userId" && song_id="$songId"');
      for (var r in list) {
        await pb.collection('favorites').delete(r.id);
      }
      return true;
    } catch (e) {
      print('Error removing favorite: $e');
      return false;
    }
  }

  Future<List<Favorite>> fetchFavoritesByUser(String userId) async {
    try {
      final pb = await getPocketbaseInstance();
      final records = await pb
          .collection('favorites')
          .getFullList(filter: 'user_id="$userId"');
      return records.map((r) => Favorite.fromJson(r.toJson())).toList();
    } catch (e) {
      print('Error fetching favorites: $e');
      return [];
    }
  }

  Future<List<Song>> fetchFavoriteSongsByUser(String userId) async {
    try {
      final favorites = await fetchFavoritesByUser(userId);
      List<Song> favoriteSongs = [];
      for (var fav in favorites) {
        final song = await _songsService.getSongById(fav.songId);
        if (song != null) favoriteSongs.add(song);
      }
      return favoriteSongs;
    } catch (e) {
      print('Error fetching favorite songs: $e');
      return [];
    }
  }
}
