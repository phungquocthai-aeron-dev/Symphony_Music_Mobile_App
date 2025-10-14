class Album {
  int albumId;
  String albumName;
  String albumImg;
  DateTime releaseDate;
  String description;
  int singerId;
  List<int> songIds;

  Album({
    required this.albumId,
    required this.albumName,
    required this.albumImg,
    required this.releaseDate,
    required this.description,
    required this.singerId,
    required this.songIds,
  });

  factory Album.fromJson(Map<String, dynamic> json) => Album(
    albumId: json['album_id'],
    albumName: json['album_name'],
    albumImg: json['album_img'],
    releaseDate: DateTime.parse(json['release_date']),
    description: json['description'],
    singerId: json['singerId'],
    songIds: List<int>.from(json['song_ids'] ?? []),
  );

  Map<String, dynamic> toJson() => {
    'album_id': albumId,
    'album_name': albumName,
    'album_img': albumImg,
    'release_date': releaseDate.toIso8601String(),
    'description': description,
    'singerId': singerId,
    'song_ids': songIds,
  };
}
