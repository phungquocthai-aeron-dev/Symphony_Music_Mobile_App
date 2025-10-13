import '../../models/album.dart';

class AlbumManager {
  final List<Album> _albums = [
    Album(
      albumId: 1,
      albumName: 'Show Của Đen',
      albumImg: 'assets/album_images/albumcuaden.jpg',
      releaseDate: DateTime(2020, 6, 1),
      description: 'Show của Đen" - Tiếng nói của thế hệ trẻ -',
      singerId: 2,
    ),
    Album(
      albumId: 2,
      albumName: 'Dreamer',
      albumImg: 'assets/album_images/rapdenvau.jpg',
      releaseDate: DateTime(2021, 3, 1),
      description: 'Những bản hit hay nhất',
      singerId: 2,
    ),
  ];

  List<Album> get albums => [..._albums];

  List<Album> findBySingerId(int singerId) {
    return _albums.where((album) => album.singerId == singerId).toList();
  }
}
