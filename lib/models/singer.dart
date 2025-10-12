class Singer {
  int singerId;
  String stageName;
  String singerAvatar;

  Singer({
    required this.singerId,
    required this.stageName,
    required this.singerAvatar,
  });

  factory Singer.fromJson(Map<String, dynamic> json) => Singer(
    singerId: json['singer_id'],
    stageName: json['stage_name'],
    singerAvatar: json['singer_avatar'],
  );

  Map<String, dynamic> toJson() => {
    'singer_id': singerId,
    'stage_name': stageName,
    'singer_avatar': singerAvatar,
  };
}
