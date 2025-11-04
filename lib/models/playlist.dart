class Playlist {
  final String? id;
  final String playlistName;
  final DateTime createdAt;
  final List<String> songIds;
  final String userId;

  Playlist({
    this.id,
    required this.playlistName,
    required this.createdAt,
    required this.songIds,
    required this.userId,
  });

  Map<String, dynamic> toJson() => {
    'playlist_name': playlistName,
    'created_at': createdAt.toIso8601String(),
    'song_ids': songIds,
    'userId': userId,
  };

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'],
      playlistName: json['playlist_name'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      songIds: List<String>.from(json['song_ids'] ?? []),
      userId: json['userId'] ?? '',
    );
  }
}
