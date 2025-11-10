import 'dart:io';

class Singer {
  final String? id;
  final String stageName;
  final String avatarUrl;
  final File? avatarFile;
  final String userId;

  Singer({
    this.id,
    required this.stageName,
    required this.userId,
    this.avatarFile,
    this.avatarUrl = '',
  });

  Singer copyWith({
    String? id,
    String? stageName,
    String? avatarUrl,
    File? avatarFile,
    String? userId,
  }) {
    return Singer(
      id: id ?? this.id,
      stageName: stageName ?? this.stageName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarFile: avatarFile ?? this.avatarFile,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() {
    return {'stage_name': stageName, 'userId': userId};
  }

  factory Singer.fromJson(Map<String, dynamic> json) {
    return Singer(
      id: json['id'],
      stageName: json['stage_name'] ?? '',
      avatarUrl: json['avatar'] ?? '',
      userId: json['userId'] ?? '',
    );
  }

  bool hasAvatar() => avatarUrl.isNotEmpty || avatarFile != null;

  String getAvatarUrl(String baseUrl) {
    if (avatarUrl.isEmpty || id == null) return '';
    return '$baseUrl/api/files/singers/$id/$avatarUrl';
  }
}
