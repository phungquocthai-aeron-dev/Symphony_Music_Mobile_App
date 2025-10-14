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
      songIds: [11, 12],
    ),
    Album(
      albumId: 2,
      albumName: 'Dreamer',
      albumImg: 'assets/album_images/rapdenvau.jpg',
      releaseDate: DateTime(2021, 3, 1),
      description: 'Những bản hit hay nhất của Đen Vâu',
      singerId: 2,
      songIds: [7, 12, 13],
    ),
  ];

  List<Album> get albums => [..._albums];

  List<Album> findBySingerId(int singerId) {
    return _albums.where((album) => album.singerId == singerId).toList();
  }

  Album findById(int albumId) {
    return _albums.firstWhere(
      (album) => album.albumId == albumId,
      orElse: () => throw Exception('Không tìm thấy Album'),
    );
  }
}
