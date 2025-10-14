class Singer {
  int singerId;
  String stageName;
  String singerAvatar;
  int userId;

  Singer({
    required this.singerId,
    required this.stageName,
    required this.singerAvatar,
    required this.userId,
  });

  factory Singer.fromJson(Map<String, dynamic> json) => Singer(
    singerId: json['singer_id'],
    stageName: json['stage_name'],
    singerAvatar: json['singer_avatar'],
    userId: json['user_id'],
  );

  Map<String, dynamic> toJson() => {
    'singer_id': singerId,
    'stage_name': stageName,
    'singer_avatar': singerAvatar,
    'user_id': userId,
  };
}
