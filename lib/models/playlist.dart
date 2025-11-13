import 'package:symphony_music_app/models/song.dart';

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

  Playlist copyWith({
    String? id,
    String? playlistName,
    DateTime? createdAt,
    List<String>? songIds,
    String? userId,
  }) {
    return Playlist(
      id: id ?? this.id,
      playlistName: playlistName ?? this.playlistName,
      createdAt: createdAt ?? this.createdAt,
      songIds: songIds ?? List.from(this.songIds),
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'playlist_name': playlistName,
    'created_at': createdAt.toIso8601String(),
    'song_ids': songIds,
    'userId': userId,
  };

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'] as String?,
      playlistName: json['playlist_name'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      songIds: List<String>.from(json['song_ids'] ?? []),
      userId: json['userId'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Playlist &&
        other.id == id &&
        other.playlistName == playlistName &&
        other.createdAt == createdAt &&
        other.userId == userId &&
        _listEquals(other.songIds, songIds);
  }

  @override
  int get hashCode =>
      id.hashCode ^
      playlistName.hashCode ^
      createdAt.hashCode ^
      songIds.hashCode ^
      userId.hashCode;

  set songs(List<Song> songs) {}

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
