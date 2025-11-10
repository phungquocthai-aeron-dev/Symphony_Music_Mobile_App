import 'package:flutter/material.dart';
import 'package:symphony_music_app/core/constants.dart';
import '../../models/singer.dart';
import '../../models/song.dart';
import '../../models/album.dart';
import '../../services/songs_service.dart';
import '../../services/albums_service.dart';

class SingerDetailScreen extends StatefulWidget {
  final String singerId;

  const SingerDetailScreen({super.key, required this.singerId});

  @override
  State<SingerDetailScreen> createState() => _SingerDetailScreenState();
}

class _SingerDetailScreenState extends State<SingerDetailScreen> {
  late Future<void> _loadDataFuture;
  Singer? singer;
  List<Song> songs = [];
  List<Album> albums = [];

  final _songsService = SongsService();
  final _albumsService = AlbumsService();

  @override
  void initState() {
    super.initState();
    _loadDataFuture = _loadData();
  }

  Future<void> _loadData() async {
    try {
      singer = null;

      songs = await _songsService.fetchSongs(); // Lấy toàn bộ bài hát
      songs = songs.where((s) => s.id == widget.singerId).toList();

      albums = await _albumsService.fetchAlbums();
      albums = albums.where((a) => a.singerId == widget.singerId).toList();
    } catch (e) {
      debugPrint('Lỗi load dữ liệu ca sĩ: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: FutureBuilder(
        future: _loadDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          if (singer == null) {
            return const Center(
              child: Text(
                "Không tìm thấy ca sĩ",
                style: TextStyle(color: AppColors.textDarkThemeColor),
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              // HEADER (ảnh ca sĩ)
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: AppColors.darkGreyColor,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    singer!.stageName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        singer!.avatarUrl.isNotEmpty
                            ? singer!.avatarUrl
                            : 'https://placehold.co/400x400',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'https://placehold.co/400x400',
                          fit: BoxFit.cover,
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [AppColors.blackColor, Colors.transparent],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // THÔNG TIN NGƯỜI NGHE + NÚT THEO DÕI
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "100.000 người nghe hàng tháng",
                        style: TextStyle(
                          color: AppColors.textDarkThemeColor,
                          fontSize: 13,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.blackColor,
                          side: const BorderSide(
                            color: AppColors.textDarkThemeColor,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                        ),
                        child: const Text(
                          "Theo dõi",
                          style: TextStyle(color: AppColors.textDarkThemeColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 🎵 DANH SÁCH BÀI HÁT
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Phổ biến",
                        style: TextStyle(
                          color: AppColors.textDarkThemeColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (songs.isEmpty)
                        const Text(
                          "Chưa có bài hát nào.",
                          style: TextStyle(color: AppColors.textSecondary),
                        )
                      else
                        ...songs.map(
                          (song) => ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 6,
                            ),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                "https:10.0.2.2:8090/api/files/songs/$song.id/$song.songImgUrl"
                                        .isNotEmpty
                                    ? "https:10.0.2.2:8090/api/files/songs/$song.id/$song.songImgUrl"
                                    : 'https://placehold.co/100x100',
                                width: 55,
                                height: 55,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Image.asset(
                                  'assets/defaults/default_cover.png',
                                  width: 55,
                                  height: 55,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            title: Text(
                              song.songName,
                              style: const TextStyle(
                                color: AppColors.textDarkThemeColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              "${song.totalListens} lượt nghe",
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // 💿 DANH SÁCH ALBUM
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Album",
                        style: TextStyle(
                          color: AppColors.textDarkThemeColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (albums.isEmpty)
                        const Text(
                          "Chưa có album nào.",
                          style: TextStyle(color: AppColors.textSecondary),
                        )
                      else
                        GridView.count(
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.75,
                          children: albums.map((album) {
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.textSecondary,
                                  width: 0.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12),
                                    ),
                                    child: Image.network(
                                      album.albumImgUrl.isNotEmpty
                                          ? album.albumImgUrl
                                          : 'https://placehold.co/200x200',
                                      width: double.infinity,
                                      height: 130,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Image.asset(
                                        'assets/defaults/default_album.png',
                                        fit: BoxFit.cover,
                                        height: 130,
                                        width: double.infinity,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          album.albumName,
                                          style: const TextStyle(
                                            color: AppColors.textDarkThemeColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          album.description,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
