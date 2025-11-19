import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/services/local_notifi.dart';
import 'package:symphony_music_app/models/user.dart';
import 'package:symphony_music_app/services/auth_service.dart';
import 'package:symphony_music_app/services/favorites_service.dart';
import 'package:symphony_music_app/ui/library.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/player_controls.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/section_card.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/extra_card.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/song_cover.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/song_info.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/contributors_card.dart';
import 'package:symphony_music_app/ui/song/song_lib/widgets/artist_intro_card.dart';

class SongScreen extends StatefulWidget {
  final Song song;

  const SongScreen({Key? key, required this.song}) : super(key: key);

  @override
  State<SongScreen> createState() => _SongScreenState();
}

class _SongScreenState extends State<SongScreen> {
  final _favoritesService = FavoritesService();
  late AuthManager _authManager;

  User? _user;
  bool _isFavorite = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _authManager = context.read<AuthManager>();
    _initFavorite();
  }

  Future<void> _initFavorite() async {
    // Lấy user đầu tiên từ PocketBase để test
    final user = await _authManager.user;
    if (user == null) {
      print("Không tìm thấy user nào trong PocketBase.");
      setState(() => _loading = false);
      return;
    }

    _user = user;

    final favorites = await _favoritesService.fetchFavoritesByUser(user.id);
    final isFav = favorites.any((f) => f.songId == widget.song.id);

    setState(() {
      _isFavorite = isFav;
      _loading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_user == null ||
        Provider.of<MusicPlayerProvider>(context, listen: false).currentSong ==
            null)
      return;

    // Lấy bài hát hiện tại từ MusicPlayerProvider
    final currentSong = Provider.of<MusicPlayerProvider>(
      context,
      listen: false,
    ).currentSong!;

    try {
      // Kiểm tra xem bài hát hiện tại có phải đã yêu thích chưa
      final favorites = await _favoritesService.fetchFavoritesByUser(_user!.id);
      bool isFav = favorites.any((f) => f.songId == currentSong.id);

      if (isFav) {
        // Xóa khỏi yêu thích
        await _favoritesService.removeFavorite(_user!.id, currentSong.id!);
      } else {
        // Thêm vào yêu thích
        await _favoritesService.addFavorite(_user!.id, currentSong.id!);
        await NotificationService.showFavoriteAddedNotification(currentSong);
      }

      // Cập nhật cờ _isFavorite dựa theo hành động vừa thực hiện
      setState(() {
        _isFavorite = !isFav;
      });
    } catch (e) {
      print("Lỗi khi thao tác yêu thích: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: Provider.of<MusicPlayerProvider>(context, listen: false),
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4E52CA), Colors.black],
            ),
          ),
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                snap: false,
                backgroundColor: Colors.transparent,
                elevation: 0,
                toolbarHeight: 50,
                automaticallyImplyLeading: false,
                leading: IconButton(
                  onPressed: () {
                    context.goNamed('home');
                  },
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                centerTitle: true,
                title: Selector<MusicPlayerProvider, Song>(
                  selector: (_, provider) =>
                      provider.currentSong ?? widget.song,
                  builder: (_, current, __) {
                    return Text(
                      current.songName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),

              SliverToBoxAdapter(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 16,
                    ),
                    child: Column(
                      children: [
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Selector<MusicPlayerProvider, Song>(
                              selector: (_, provider) =>
                                  provider.currentSong ?? widget.song,
                              builder: (_, current, __) {
                                return SongCover(song: current);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Selector<MusicPlayerProvider, Song>(
                          selector: (_, provider) =>
                              provider.currentSong ?? widget.song,
                          builder: (_, current, __) {
                            if (_user != null) {
                              _favoritesService
                                  .fetchFavoritesByUser(_user!.id)
                                  .then((favs) {
                                    bool isFav = favs.any(
                                      (f) => f.songId == current.id,
                                    );
                                    if (isFav != _isFavorite) {
                                      setState(() {
                                        _isFavorite = isFav;
                                      });
                                    }
                                  });
                            }
                            return SongInfo(
                              key: ValueKey(current.id),
                              song: current,
                              isFavorite: _isFavorite,
                              onFavoriteToggle: _toggleFavorite,
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        const PlayerControls(),
                        const SizedBox(height: 30),
                        Selector<MusicPlayerProvider, Song>(
                          selector: (_, provider) =>
                              provider.currentSong ?? widget.song,
                          builder: (_, current, __) {
                            return SectionCard(
                              title: "Khám phá ${current.author}",
                              content: Row(
                                children: [
                                  ExtraCard(
                                    text: "Các bài hát của ${current.author}",
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => LibraryScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 10),
                                  ExtraCard(
                                    text: "Tương tự như ${current.author}",
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => LibraryScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 10),
                                  ExtraCard(
                                    text: "Tương tự ${current.songName}",
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => LibraryScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        Selector<MusicPlayerProvider, Song>(
                          selector: (_, provider) =>
                              provider.currentSong ?? widget.song,
                          builder: (_, current, __) {
                            return ContributorsCard(song: current);
                          },
                        ),
                        const SizedBox(height: 20),
                        Selector<MusicPlayerProvider, Song>(
                          selector: (_, provider) =>
                              provider.currentSong ?? widget.song,
                          builder: (_, current, __) {
                            return ArtistIntroCard(
                              song: current,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LibraryScreen(),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 300),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
