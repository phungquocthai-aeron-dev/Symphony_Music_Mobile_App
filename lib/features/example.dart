import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_player_provider.dart';
import 'package:symphony_music_app/core/constants.dart';

class ExampleScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, child) {
        final topSongs = musicProvider.getTopSongs(5);
        return Padding(
          padding: EdgeInsets.all(8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BannerSlider(),
                SizedBox(height: 16),

                // ----------------- Bài hát thịnh hàng -----------------
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Thịnh Hành',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              print("Xem bài hát thịnh hành");
                            },
                            child: Text(
                              "Xem tất cả >",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    /// Danh sách album ngang
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: topSongs.length,
                        itemBuilder: (context, index) {
                          final item = topSongs[index];
                          return RecentItem(
                            imagePath: item.songImg,
                            title: item.songName,
                            onPressed: () {
                              // Truyền song vào arguments
                              musicProvider.playSong(topSongs[index]);
                              Navigator.pushNamed(
                                context,
                                '/song',
                                arguments: topSongs[index],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                //---------------------------------------------------

                // ----------------- Ca sĩ nổi bật -----------------
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ca Sĩ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              print("Xem ca sĩ thịnh hành");
                            },
                            child: Text(
                              "Xem tất cả >",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    /// Danh sách album ngang
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: topSongs.length,
                        itemBuilder: (context, index) {
                          final item = topSongs[index];
                          return RecentItem(
                            imagePath: item.songImg,
                            title: item.songName,
                            onPressed: () {
                              // Truyền song vào arguments
                              musicProvider.playSong(topSongs[index]);
                              Navigator.pushNamed(
                                context,
                                '/song',
                                arguments: topSongs[index],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                // ---------------------------------------------------

                // ----------------- Album nổi bật -----------------
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Album Nổi Bật',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              print("Xem album");
                            },
                            child: Text(
                              "Xem tất cả >",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    /// Danh sách album ngang
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: topSongs.length,
                        itemBuilder: (context, index) {
                          final item = topSongs[index];
                          return RecentItem(
                            imagePath: item.songImg,
                            title: item.songName,
                            onPressed: () {
                              // Truyền song vào arguments
                              musicProvider.playSong(topSongs[index]);
                              Navigator.pushNamed(
                                context,
                                '/song',
                                arguments: topSongs[index],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                // ---------------------------------------------------

                // ----------------- Thể loại -----------------
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Thể loại',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              print("Xem thể loại");
                            },
                            child: Text(
                              "Xem tất cả >",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// Danh sách album ngang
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
                ),
                const SizedBox(height: 8),
                // ---------------------------------------------------

                // ----------------- Bài hát của bạn -----------------
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Bài Hát Của Bạn',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              print("Xem tất cả bài hát");
                            },
                            child: Text(
                              "Xem tất cả >",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: musicProvider.playlist.length,
                      itemBuilder: (context, index) {
                        final song = musicProvider.playlist[index];
                        final isCurrentSong =
                            musicProvider.currentSong?.songId == song.songId;

                        return ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: song.songImg.isNotEmpty
                                  ? DecorationImage(
                                      image: AssetImage(song.songImg),
                                      fit: BoxFit.cover,
                                      onError: (_, __) {},
                                    )
                                  : null,
                              color: Colors.blue[100],
                            ),
                            child: song.songImg.isEmpty
                                ? Icon(
                                    Icons.music_note,
                                    color: AppColors.primaryColor,
                                  )
                                : (isCurrentSong && musicProvider.isPlaying)
                                ? Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.volume_up,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          title: GestureDetector(
                            onTap: () {
                              // Truyền song vào arguments
                              musicProvider.playSong(song);
                              Navigator.pushNamed(
                                context,
                                '/song',
                                arguments: song,
                              );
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
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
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
                ),
                //---------------------------------------------------
                SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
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

class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key});

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<String> banners = [
    "assets/home_images/banner1.jpg",
    "assets/home_images/banner2.jpg",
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
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: AssetImage(banners[index]),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),

        /// Indicator chấm nhỏ
        Positioned(
          top: 8,
          right: 24,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              banners.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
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
            /// Ảnh
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                imagePath,
                height: 120,
                width: 140,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),

            /// Tên playlist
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
