class Playlist {
  int playlistId;
  String playlistName;
  DateTime createdAt;
  List<int> songIds;
  int userId;

  Playlist({
    required this.playlistId,
    required this.playlistName,
    required this.createdAt,
    required this.songIds,
    required this.userId,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
    playlistId: json['playlist_id'],
    playlistName: json['playlist_name'],
    createdAt: DateTime.parse(json['created_at']),
    songIds: List<int>.from(json['song_ids'] ?? []),
    userId: json['user_id'],
  );

  Map<String, dynamic> toJson() => {
    'playlist_id': playlistId,
    'playlist_name': playlistName,
    'created_at': createdAt.toIso8601String(),
    'song_ids': songIds,
    'user_id': userId,
  };
}
