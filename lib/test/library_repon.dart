import '../models/album.dart';

class LibraryRepon {
  Future<List<Album>> fetchAlbums() async {
    await Future.delayed(const Duration(seconds: 1));
    return [];
  }
}
