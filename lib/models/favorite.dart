class Favorite {
  final String userId;
  final String songId;
  final DateTime favoritedAt;

  Favorite({
    required this.userId,
    required this.songId,
    required this.favoritedAt,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) => Favorite(
    userId: json['user_id'],
    songId: json['song_id'],
    favoritedAt: DateTime.parse(json['favorited_at']),
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'song_id': songId,
    'favorited_at': favoritedAt.toIso8601String(),
  };
}
