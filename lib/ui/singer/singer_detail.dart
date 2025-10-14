import 'package:flutter/material.dart';
import 'package:symphony_music_app/core/constants.dart';
import '../../models/singer.dart';
import '../../models/song.dart';
import '../../models/album.dart';
import '../../data/singer_manager.dart';
import '../../data/song_manager.dart';
import '../../data/album_manager.dart';

class SingerDetailScreen extends StatefulWidget {
  final int singerId;

  const SingerDetailScreen({super.key, required this.singerId});

  @override
  State<SingerDetailScreen> createState() => _SingerDetailScreenState();
}

class _SingerDetailScreenState extends State<SingerDetailScreen> {
  late Singer? singer;
  late List<Song> songs;
  late List<Album> albums;

  @override
  void initState() {
    super.initState();

    // Lấy dữ liệu
    singer = SingerManager().findById(widget.singerId);
    songs = SongManager().findBySingerId(widget.singerId);
    albums = AlbumManager().findBySingerId(widget.singerId);
  }

  @override
  Widget build(BuildContext context) {
    if (singer == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Không tìm thấy ca sĩ",
            style: TextStyle(color: AppColors.textDarkThemeColor),
          ),
        ),
        backgroundColor: AppColors.blackColor,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: CustomScrollView(
        slivers: [
          // Header có ảnh ca sĩ
          SliverAppBar(
            expandedHeight: 320,
            backgroundColor: AppColors.darkGreyColor,
            pinned: true,
            toolbarHeight: 40,
            leadingWidth: 30,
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
                  Image.asset(singer!.singerAvatar, fit: BoxFit.cover),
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

          // Thông tin ca sĩ (người nghe + theo dõi + play/pause)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Bên trái: ảnh avatar + người nghe hàng tháng + nút theo dõi
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "100.000 người nghe hàng tháng",
                            style: const TextStyle(
                              color: AppColors.textDarkThemeColor,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ElevatedButton(
                            onPressed: () {
                              // TODO: xử lý theo dõi
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.blackColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(
                                  color: AppColors.textDarkThemeColor,
                                ),
                              ),
                            ),
                            child: const Text(
                              "Theo dõi",
                              style: TextStyle(
                                color: AppColors.textDarkThemeColor,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Bên phải: nút play/pause
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.play_arrow,
                        color: AppColors.blackColor,
                        size: 28,
                      ),
                      onPressed: () {
                        // TODO: xử lý phát nhạc
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Danh sách bài hát phổ biến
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
                        contentPadding: const EdgeInsets.symmetric(vertical: 6),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            song.songImg,
                            width: 55,
                            height: 55,
                            fit: BoxFit.cover,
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
                        trailing: PopupMenuButton<String>(
                          color: AppColors.darkGreyColor,
                          icon: const Icon(
                            Icons.more_vert,
                            color: AppColors.textDarkThemeColor,
                          ),
                          onSelected: (value) {
                            if (value == 'favorite') {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Đã thêm vào yêu thích'),
                                ),
                              );
                            } else if (value == 'playlist') {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Đã thêm vào playlist'),
                                ),
                              );
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'favorite',
                              child: Text('Thêm vào yêu thích'),
                            ),
                            PopupMenuItem(
                              value: 'playlist',
                              child: Text('Thêm vào playlist'),
                            ),
                          ],
                        ),
                        onTap: () {
                          // TODO: chuyển sang trang phát nhạc
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Danh sách album
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 24,
                bottom: 150,
                left: 16,
                right: 16,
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
                        return GestureDetector(
                          onTap: () {
                            // TODO: chuyển sang trang chi tiết album
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.textSecondary,
                                width: 0.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.blackColor.withAlpha(150),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12),
                                  ),
                                  child: Image.asset(
                                    album.albumImg,
                                    width: double.infinity,
                                    height: 130,
                                    fit: BoxFit.cover,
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
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
