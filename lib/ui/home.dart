import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import '../providers/music_player_provider.dart';
import 'package:symphony_music_app/core/constants.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, child) {
        final topSongs = SongsManager().getTopSongs(5);
        return Padding(
          padding: EdgeInsets.all(8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BannerSlider(),
                const SizedBox(height: 16),

                // ----------------- Bài hát thịnh hàng -----------------
                _buildHorizontalSongList(
                  context,
                  topSongs,
                  musicProvider,
                  title: "Thịnh Hành",
                ),

                // ----------------- Ca sĩ nổi bật -----------------
                _buildHorizontalSongList(
                  context,
                  topSongs,
                  musicProvider,
                  title: "Ca Sĩ",
                ),

                // ----------------- Album nổi bật -----------------
                _buildHorizontalSongList(
                  context,
                  topSongs,
                  musicProvider,
                  title: "Album Nổi Bật",
                ),

                // ----------------- Thể loại -----------------
                _buildCategoriesSection(),

                // ----------------- Bài hát của bạn -----------------
                _buildUserSongsSection(context, musicProvider),

                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHorizontalSongList(
    BuildContext context,
    List songs,
    MusicPlayerProvider musicProvider, {
    required String title,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () => print("Xem $title"),
                child: const Text(
                  "Xem tất cả >",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              return RecentItem(
                imagePath: song.songImgUrl, // sử dụng URL PocketBase
                title: song.songName,
                onPressed: () {
                  musicProvider.playSong(song);
                  Navigator.pushNamed(context, '/song', arguments: song);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Thể loại',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text("Xem tất cả >", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTag("#hip hop việt nam", () {}),
                const SizedBox(width: 12),
                _buildTag("#vietnamese trap", () {}),
                const SizedBox(width: 12),
                _buildTag("#pop rap", () {}),
                const SizedBox(width: 12),
                _buildTag("#indie vibe", () {}),
                const SizedBox(width: 12),
                _buildTag("#ballad chill", () {}),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserSongsSection(
    BuildContext context,
    MusicPlayerProvider musicProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Bài Hát Của Bạn',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text("Xem tất cả >", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: musicProvider.playlist.length,
          itemBuilder: (context, index) {
            final song = musicProvider.playlist[index];
            final isCurrentSong = musicProvider.currentSong?.id == song.id;

            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: song.songImgUrl.isNotEmpty
                    ? Image.network(
                        song.songImgUrl,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 50,
                        height: 50,
                        color: Colors.blue[100],
                        child: const Icon(
                          Icons.music_note,
                          color: AppColors.primaryColor,
                        ),
                      ),
              ),
              title: GestureDetector(
                onTap: () {
                  musicProvider.playSong(song);
                  Navigator.pushNamed(context, '/song', arguments: song);
                },
                child: Text(
                  song.songName,
                  style: TextStyle(
                    fontWeight: isCurrentSong
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isCurrentSong
                        ? AppColors.primaryColor
                        : AppColors.textDarkThemeColor,
                  ),
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(song.author),
                  Text(
                    '${song.totalListens} lượt nghe',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              trailing: Icon(
                isCurrentSong && musicProvider.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow,
              ),
              onTap: () {
                if (isCurrentSong) {
                  musicProvider.togglePlayPause();
                } else {
                  musicProvider.playSong(song);
                }
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildTag(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.music_note,
              color: AppColors.textDarkThemeColor,
              size: 40,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textDarkThemeColor),
          ),
        ],
      ),
    );
  }
}

// BannerSlider dùng NetworkImage
class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key});

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<String> banners = [
    "https://your-pocketbase-url.com/files/banner1.jpg",
    "https://your-pocketbase-url.com/files/banner2.jpg",
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: NetworkImage(banners[index]),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
        Positioned(
          top: 8,
          right: 24,
          child: Row(
            children: List.generate(
              banners.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 12 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index ? Colors.white : Colors.grey,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class RecentItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final void Function()? onPressed;

  const RecentItem({
    super.key,
    required this.imagePath,
    required this.title,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imagePath.isNotEmpty
                  ? Image.network(
                      imagePath,
                      height: 120,
                      width: 140,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 120,
                      width: 140,
                      color: Colors.grey[800],
                      child: const Icon(
                        Icons.music_note,
                        color: AppColors.textDarkThemeColor,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
