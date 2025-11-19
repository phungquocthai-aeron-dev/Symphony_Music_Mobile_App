import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import 'package:symphony_music_app/managers/follows_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import '../../models/singer.dart';
import '../../models/song.dart';
import '../../models/album.dart';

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

  final _songsManager = SongsManager();
  final _albumsManager = AlbumsManager();

  late Future<void> _loadFollowedFuture;

  @override
  void initState() {
    super.initState();
    _loadDataFuture = _loadData();
    final followManager = context.read<FollowManager>();
    _loadFollowedFuture = followManager.fetchFollowedSingers();
  }

  Future<void> _loadData() async {
    try {
      final singerManager = context.read<SingersManager>();
      await singerManager.fetchSingers();
      singer = singerManager.findById(widget.singerId);

      await _songsManager.fetchSongs();
      songs = _songsManager.songs
          .where((s) => s.singerIds.contains(widget.singerId))
          .toList();

      await _albumsManager.fetchAlbums();
      albums = _albumsManager.albums
          .where((a) => a.singerId == widget.singerId)
          .toList();
    } catch (e) {
      debugPrint('Lỗi load dữ liệu ca sĩ: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: themeProvider.blackColor,
      body: FutureBuilder(
        future: _loadDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: themeProvider.primaryColor,
              ),
            );
          }

          if (singer == null) {
            return Center(
              child: Text(
                "Không tìm thấy ca sĩ",
                style: TextStyle(color: themeProvider.textPrimary),
              ),
            );
          }

          final totalListens = songs.fold<int>(
            0,
            (sum, s) => sum + s.totalListens,
          );

          final followManager = context.watch<FollowManager>();
          final isFollowing = followManager.isFollowing(widget.singerId);

          final musicProvider = context.read<MusicPlayerProvider>();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: themeProvider.primaryColor,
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
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              themeProvider.blackColor,
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "$totalListens lượt nghe",
                        style: TextStyle(
                          color: themeProvider.textPrimary,
                          fontSize: 13,
                        ),
                      ),

                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              await followManager.toggleFollow(widget.singerId);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeProvider.blackColor,
                              side: BorderSide(
                                color: themeProvider.textPrimary,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                            ),
                            child: Text(
                              isFollowing ? "Đang theo dõi" : "Theo dõi",
                              style: TextStyle(
                                color: themeProvider.textPrimary,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: themeProvider.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Phổ biến",
                        style: TextStyle(
                          color: themeProvider.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (songs.isEmpty)
                        Text(
                          "Chưa có bài hát nào.",
                          style: TextStyle(color: themeProvider.lightGreyColor),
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
                                song.songImgUrl.isNotEmpty
                                    ? song.songImgUrl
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
                              style: TextStyle(
                                color: themeProvider.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              "${song.totalListens} lượt nghe",
                              style: TextStyle(
                                color: themeProvider.lightGreyColor,
                                fontSize: 12,
                              ),
                            ),

                            trailing: PopupMenuButton<String>(
                              color: themeProvider.darkGreyColor,
                              icon: Icon(
                                Icons.more_vert,
                                color: themeProvider.textPrimary,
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
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'favorite',
                                  child: Text(
                                    'Thêm vào yêu thích',
                                    style: TextStyle(
                                      color: themeProvider.textPrimary,
                                    ),
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'playlist',
                                  child: Text(
                                    'Thêm vào playlist',
                                    style: TextStyle(
                                      color: themeProvider.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            onTap: () {
                              musicProvider.playSong(song);
                              context.push('/song/${song.id}');
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Album",
                        style: TextStyle(
                          color: themeProvider.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (albums.isEmpty)
                        Text(
                          "Chưa có album nào.",
                          style: TextStyle(color: themeProvider.lightGreyColor),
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
                                if (album.id != null) {
                                  context.pushNamed(
                                    'album_detail',
                                    pathParameters: {'id': album.id!},
                                  );
                                } else {
                                  debugPrint('Album này chưa có ID');
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: themeProvider.lightGreyColor,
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
                                            style: TextStyle(
                                              color: themeProvider.textPrimary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            album.description,
                                            style: TextStyle(
                                              color:
                                                  themeProvider.lightGreyColor,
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
                      SizedBox(height: 110),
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
