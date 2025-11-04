class Follow {
  final String userId;
  final String singerId;
  final DateTime followAt;

  Follow({
    required this.userId,
    required this.singerId,
    required this.followAt,
  });

  factory Follow.fromJson(Map<String, dynamic> json) => Follow(
    userId: json['user_id'],
    singerId: json['singer_id'],
    followAt: DateTime.parse(json['follow_at']),
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'singer_id': singerId,
    'follow_at': followAt.toIso8601String(),
  };
}
