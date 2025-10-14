import '../../models/playlist.dart';

class PlaylistManager {
  final List<Playlist> _playlists = [
    Playlist(
      playlistId: 1,
      playlistName: 'Nhạc Chill Buổi Tối',
      createdAt: DateTime(2023, 7, 10),
      songIds: [12, 50, 7, 36, 5, 4, 37, 38, 11],
      userId: 1,
    ),
    Playlist(
      playlistId: 2,
      playlistName: 'Yêu Đời',
      createdAt: DateTime(2024, 1, 5),
      songIds: [29, 12, 2, 36, 37, 43, 50, 52, 55, 27, 16, 14],
      userId: 1,
    ),
    Playlist(
      playlistId: 3,
      playlistName: 'Tập Gym Siêu Cháy',
      createdAt: DateTime(2024, 5, 15),
      songIds: [7, 9, 10, 12],
      userId: 1,
    ),
    Playlist(
      playlistId: 3,
      playlistName: 'Cảm Thấy Trưởng Thành',
      createdAt: DateTime(2024, 5, 15),
      songIds: [22, 23, 54, 24, 25],
      userId: 1,
    ),
  ];

  List<Playlist> get playlists => [..._playlists];

  Playlist findById(int playlistId) {
    return _playlists.firstWhere(
      (playlist) => playlist.playlistId == playlistId,
      orElse: () => throw Exception('Không tìm thấy Playlist'),
    );
  }

  List<Playlist> findBySongId(int songId) {
    return _playlists
        .where((playlist) => playlist.songIds.contains(songId))
        .toList();
  }
}
