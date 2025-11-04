import 'package:flutter/foundation.dart';
import '../models/favorite.dart';
import '../models/song.dart';
import '../services/favorites_service.dart';
import '../services/songs_service.dart';

class FavoritesManager with ChangeNotifier {
  final FavoritesService _favoritesService = FavoritesService();
  final SongsService _songsService = SongsService();

  List<Favorite> _favorites = [];
  List<Song> _favoriteSongs = [];

  List<Favorite> get favorites => [..._favorites];
  List<Song> get favoriteSongs => [..._favoriteSongs];

  Future<void> fetchFavorites(String userId) async {
    _favorites = await _favoritesService.fetchFavoritesByUser(userId);
    _favoriteSongs = await _favoritesService.fetchFavoriteSongsByUser(userId);
    notifyListeners();
  }

  Future<void> addFavorite(String userId, String songId) async {
    final fav = await _favoritesService.addFavorite(userId, songId);
    if (fav != null) {
      _favorites.add(fav);
      final song = await _songsService.getSongById(songId);
      if (song != null) _favoriteSongs.add(song);
      notifyListeners();
    }
  }

  Future<void> removeFavorite(String userId, String songId) async {
    final success = await _favoritesService.removeFavorite(userId, songId);
    if (success) {
      _favorites.removeWhere((f) => f.userId == userId && f.songId == songId);
      _favoriteSongs.removeWhere((s) => s.id == songId);
      notifyListeners();
    }
  }

  bool isFavorite(String userId, String songId) {
    return _favorites.any((f) => f.userId == userId && f.songId == songId);
  }
}
