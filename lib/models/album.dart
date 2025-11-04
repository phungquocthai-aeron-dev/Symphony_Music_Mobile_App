import 'dart:io';

class Album {
  final String? id;
  final String albumName;
  final String description;
  final DateTime releaseDate;
  final bool isActive;

  final File? albumImage;
  final String albumImgUrl;

  final List<String> songIds;
  final String singerId;

  Album({
    this.id,
    required this.albumName,
    required this.description,
    required this.releaseDate,
    required this.singerId,
    required this.songIds,
    this.isActive = true,
    this.albumImage,
    this.albumImgUrl = '',
  });

  Album copyWith({
    String? id,
    String? albumName,
    String? description,
    DateTime? releaseDate,
    bool? isActive,
    File? albumImage,
    String? albumImgUrl,
    List<String>? songIds,
    String? singerId,
  }) {
    return Album(
      id: id ?? this.id,
      albumName: albumName ?? this.albumName,
      description: description ?? this.description,
      releaseDate: releaseDate ?? this.releaseDate,
      isActive: isActive ?? this.isActive,
      albumImage: albumImage ?? this.albumImage,
      albumImgUrl: albumImgUrl ?? this.albumImgUrl,
      songIds: songIds ?? this.songIds,
      singerId: singerId ?? this.singerId,
    );
  }

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id'],
      albumName: json['album_name'] ?? '',
      description: json['description'] ?? '',
      releaseDate: json['release_date'] != null
          ? DateTime.parse(json['release_date'])
          : DateTime.now(),
      isActive: json['is_active'] ?? true,
      albumImgUrl: json['album_img'] ?? '',
      albumImage: null,
      singerId: json['singer_id'] ?? '',
      songIds: List<String>.from(json['song_ids'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'album_name': albumName,
      'description': description,
      'release_date': releaseDate.toIso8601String(),
      'is_active': isActive,
      'album_img': albumImgUrl,
      'singer_id': singerId,
      'song_ids': songIds,
    };
  }

  bool hasImage() {
    return albumImage != null || albumImgUrl.isNotEmpty;
  }
}
