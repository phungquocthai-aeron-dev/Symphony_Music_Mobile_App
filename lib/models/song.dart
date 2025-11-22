import 'dart:io';

class Song {
  final String? id;
  final String songName;
  final String author;
  final int totalListens;
  final bool isActive;
  final DateTime createdAt;

  final File? songFile;
  final File? songImage;
  final File? lrcFile;
  final File? lyricFile;

  final String songFileUrl;
  final String songImgUrl;
  final String lrcFileUrl;
  final String lyricFileUrl;

  final List<String> singerIds;
  final List<String> categoryIds;

  Song({
    required this.id,
    required this.songName,
    required this.author,
    required this.totalListens,
    required this.createdAt,
    required this.isActive,
    this.songFile,
    this.songImage,
    this.lrcFile,
    this.lyricFile,
    this.songFileUrl = '',
    this.songImgUrl = '',
    this.lrcFileUrl = '',
    this.lyricFileUrl = '',
    required this.singerIds,
    required this.categoryIds,
  });

  Song copyWith({
    String? id,
    String? songName,
    String? author,
    int? totalListens,
    String? lyric,
    bool? isActive,
    bool? isFavorite,
    DateTime? createdAt,
    File? songFile,
    File? songImage,
    File? lrcFile,
    File? lyricFile,
    String? songFileUrl,
    String? songImgUrl,
    String? lrcFileUrl,
    String? lyricFileUrl,
    List<String>? singerIds,
    List<String>? categoryIds,
  }) {
    return Song(
      id: id ?? this.id,
      songName: songName ?? this.songName,
      author: author ?? this.author,
      totalListens: totalListens ?? this.totalListens,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      songFile: songFile ?? this.songFile,
      songImage: songImage ?? this.songImage,
      lrcFile: lrcFile ?? this.lrcFile,
      lyricFile: lyricFile ?? this.lyricFile,
      songFileUrl: songFileUrl ?? this.songFileUrl,
      songImgUrl: songImgUrl ?? this.songImgUrl,
      lrcFileUrl: lrcFileUrl ?? this.lrcFileUrl,
      lyricFileUrl: lyricFileUrl ?? this.lyricFileUrl,
      singerIds: singerIds ?? this.singerIds,
      categoryIds: categoryIds ?? this.categoryIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'song_name': songName,
      'author': author,
      'total_listens': totalListens,
      'is_active': isActive,
      'singer_ids': singerIds,
      'category_ids': categoryIds,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'],
      songName: json['song_name'] ?? '',
      author: json['author'] ?? '',
      totalListens: (json['total_listens'] is int)
          ? json['total_listens']
          : int.tryParse('${json['total_listens'] ?? 0}') ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      isActive: json['is_active'] ?? true,
      songFileUrl: json['song_file'] ?? '',
      songImgUrl: json['song_img'] ?? '',
      lrcFileUrl: json['lrc_file'] ?? '',
      lyricFileUrl: json['lyric_file'] ?? '',
      singerIds: List<String>.from(json['singer_ids'] ?? []),
      categoryIds: List<String>.from(json['category_ids'] ?? []),
    );
  }

  bool hasAnyFile() {
    return songFile != null ||
        songFileUrl.isNotEmpty ||
        songImage != null ||
        songImgUrl.isNotEmpty ||
        lrcFile != null ||
        lrcFileUrl.isNotEmpty ||
        lyricFile != null ||
        lyricFileUrl.isNotEmpty;
  }

  String get fullSongUrl {
    if (songFileUrl.isEmpty) return '';
    return 'https://YOUR_POCKETBASE_URL/api/files/songs/$id/$songFileUrl';
  }
}
