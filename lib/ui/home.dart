import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/managers/playlists_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/models/album.dart';
import 'package:symphony_music_app/models/singer.dart';
import 'package:symphony_music_app/models/user.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import 'package:symphony_music_app/widgets/app_drawer.dart';
import 'package:symphony_music_app/widgets/custom_app_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<void> _fetchSongsFuture;
  late Future<void> _fetchSingersFuture;
  late Future<void> _fetchAlbumsFuture;

  @override
  void initState() {
    super.initState();
    // fetch dữ liệu từ PocketBase thông qua SongsManager
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      _fetchSongsFuture = context.read<SongsManager>().fetchSongs();
      _fetchSingersFuture = context.read<SingersManager>().fetchSingers();
      _fetchAlbumsFuture = context.read<AlbumsManager>().fetchAlbums();

      context.read<PlaylistsManager>().fetchPlaylists(
        context.read<AuthManager>().user!.id,
      );
    } catch (e) {
      print('Error fetching data');
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthManager>().user;

    return Scaffold(
      appBar: CustomAppBar(title: 'Groovy', currentUser: currentUser),
      drawer: AppDrawer(currentUser: currentUser),
      body: FutureBuilder(
        future: _fetchSongsFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: () => _fetchData(),
            child: const SongListBody(),
          );
        },
      ),
    );
  }
}

// =================== Nội dung chính sau khi load xong ===================
class SongListBody extends StatelessWidget {
  const SongListBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<SongsManager, MusicPlayerProvider, ThemeProvider>(
      builder: (context, songsManager, musicProvider, themeProvider, _) {
        // Lấy dữ liệu
        final topSongs = songsManager.getTopSongs(5);

        final topSingers = context
            .read<SingersManager>()
            .getTopSingersByListens(songsManager: songsManager, quantity: 5);

        final topAlbums = context.read<AlbumsManager>().getTopAlbumsByListens(
          songsManager: songsManager,
          quantity: 5,
        );
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BannerSlider(),
                const SizedBox(height: 16),
                _buildHorizontalSongList(
                  context,
                  topSongs,
                  musicProvider,
                  themeProvider,
                  title: "Thịnh hành",
                ),
                _buildHorizontalSingerList(
                  context,
                  topSingers,
                  musicProvider,
                  themeProvider,
                  title: "Ca sĩ nổi bật",
                ),
                _buildHorizontalAlbumList(
                  context,
                  topAlbums,
                  musicProvider,
                  themeProvider,
                  title: "Album nổi bật",
                ),
                _buildUserSongsSection(context, musicProvider, themeProvider),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------- DANH SÁCH BÀI HÁT DẠNG NGANG ----------------
  Widget _buildHorizontalSongList(
    BuildContext context,
    List songs,
    MusicPlayerProvider musicProvider,
    ThemeProvider themeProvider, {
    required String title,
  }) {
    if (songs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          "Không có dữ liệu $title.",
          style: TextStyle(color: themeProvider.textPrimary),
        ),
      );
    }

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
              // GestureDetector(
              //   onTap: () => print("Xem $title"),
              //   child: const Text(
              //     "Xem tất cả >",
              //     style: TextStyle(color: themeProvider.grey),
              //   ),
              // ),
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
                imagePath: song.songImgUrl,
                title: song.songName,
                onPressed: () {
                  musicProvider.playSong(song);
                  context.pushNamed(
                    'song',
                    pathParameters: {'id': song.id.toString()},
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------- DANH SÁCH CA SĨ DẠNG NGANG ----------------
  Widget _buildHorizontalSingerList(
    BuildContext context,
    List<Singer> singers,
    MusicPlayerProvider musicProvider,
    ThemeProvider themeProvider, {
    required String title,
  }) {
    if (singers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          "Không có dữ liệu $title.",
          style: TextStyle(color: themeProvider.textPrimary),
        ),
      );
    }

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
              // GestureDetector(
              //   onTap: () => print("Xem $title"),
              //   child: const Text(
              //     "Xem tất cả >",
              //     style: TextStyle(color: themeProvider.grey),
              //   ),
              // ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: singers.length,
            itemBuilder: (context, index) {
              final singer = singers[index];
              return RecentItem(
                imagePath: singer.avatarUrl,
                title: singer.stageName,
                onPressed: () {
                  context.goNamed(
                    "singer_detail",
                    pathParameters: {'id': singer.id.toString()},
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------- DANH SÁCH BÀI HÁT CỦA NGƯỜI DÙNG ----------------
  Widget _buildUserSongsSection(
    BuildContext context,
    MusicPlayerProvider musicProvider,
    ThemeProvider themeProvider,
  ) {
    if (musicProvider.playlist.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Chưa có bài hát nào trong playlist của bạn.',
          style: TextStyle(color: Colors.grey[400]),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Bài hát của bạn',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                        child: Icon(
                          Icons.music_note,
                          color: themeProvider.textPrimary,
                        ),
                      ),
              ),
              title: Text(
                song.songName,
                style: TextStyle(
                  fontWeight: isCurrentSong
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isCurrentSong
                      ? themeProvider.primaryColor
                      : themeProvider.textPrimary,
                ),
              ),
              subtitle: Text(
                song.author,
                style: TextStyle(fontWeight: FontWeight.normal),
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
}

Widget _buildHorizontalAlbumList(
  BuildContext context,
  List<Album> albums,
  MusicPlayerProvider musicProvider,
  ThemeProvider themeProvider, {
  required String title,
}) {
  if (albums.isEmpty) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        "Không có dữ liệu.",
        style: TextStyle(color: themeProvider.textPrimary),
      ),
    );
  }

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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            // GestureDetector(
            //   onTap: () => print("Xem tất cả $title"),
            //   child: const Text(
            //     "Xem tất cả >",
            //     style: TextStyle(color: themeProvider.grey),
            //   ),
            // ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 180,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: albums.length,
          itemBuilder: (context, index) {
            final album = albums[index];
            return RecentItem(
              imagePath: album.albumImgUrl,
              title: album.albumName,
              onPressed: () {
                context.pushNamed(
                  'album_detail',
                  pathParameters: {'id': album.id!},
                );
              },
            );
          },
        ),
      ),
    ],
  );
}

// =================== BANNER SLIDER ===================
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
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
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
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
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
            Positioned(
              bottom: 16,
              right: 24,
              child: Row(
                children: List.generate(
                  banners.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 12 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? themeProvider.whiteColor
                          : themeProvider.lightGreyColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// =================== ITEM BÀI HÁT ===================
class RecentItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final VoidCallback? onPressed;

  const RecentItem({
    super.key,
    required this.imagePath,
    required this.title,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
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
                          color: themeProvider.lightGreyColor,
                          child: Icon(
                            Icons.music_note,
                            color: themeProvider.textPrimary,
                          ),
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: themeProvider.whiteColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
