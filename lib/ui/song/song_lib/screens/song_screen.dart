import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/managers/follows_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/models/singer.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import 'package:symphony_music_app/services/local_notifi.dart';
import 'package:symphony_music_app/models/user.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/managers/favorites_manager.dart';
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
  late AuthManager _authManager;
  late FavoritesManager _favoritesManager;
  User? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();

    _authManager = context.read<AuthManager>();
    _favoritesManager = context.read<FavoritesManager>();

    _initData();

    final followManager = context.read<FollowManager>();
    followManager.fetchFollowedSingers();

    final singerManager = context.read<SingersManager>();
    singerManager.fetchSingers();
  }

  Future<void> _initData() async {
    final user = await _authManager.user;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    _user = user;
    await _favoritesManager.fetchFavorites(user.id);
    setState(() => _loading = false);
  }

  Future<void> _toggleFavorite() async {
    if (_user == null) return;

    final musicProvider = Provider.of<MusicPlayerProvider>(
      context,
      listen: false,
    );
    final currentSong = musicProvider.currentSong ?? widget.song;

    try {
      final singerManager = context.read<SingersManager>();
      final singers = singerManager.findByIds(currentSong.singerIds);

      final singerName = singers.isNotEmpty
          ? singers.map((s) => s.stageName).join(', ')
          : "Nghệ sĩ";

      if (_favoritesManager.isFavorite(_user!.id, currentSong.id!)) {
        await _favoritesManager.removeFavorite(_user!.id, currentSong.id!);
      } else {
        await _favoritesManager.addFavorite(_user!.id, currentSong.id!);
        await NotificationService.showFavoriteAddedNotification(
          currentSong,
          singerName,
        );
      }

      setState(() {});
    } catch (e) {
      print("Lỗi khi thao tác yêu thích: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, theme, _) {
        return ChangeNotifierProvider.value(
          value: Provider.of<MusicPlayerProvider>(context, listen: false),
          child: Scaffold(
            extendBodyBehindAppBar: true,
            backgroundColor: theme.blackColor,
            body: Stack(
              children: [
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.primaryColor,
                        theme.primaryColor.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      floating: true,
                      snap: false,
                      elevation: 0,
                      toolbarHeight: 50,
                      automaticallyImplyLeading: false,
                      backgroundColor: Colors.transparent,
                      leading: IconButton(
                        onPressed: () => context.goNamed('home'),
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: theme.whiteColor,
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
                              Selector2<
                                MusicPlayerProvider,
                                FavoritesManager,
                                bool
                              >(
                                selector: (_, musicProvider, favManager) {
                                  final currentSong =
                                      musicProvider.currentSong ?? widget.song;
                                  if (_user == null) return false;
                                  return favManager.isFavorite(
                                    _user!.id,
                                    currentSong.id!,
                                  );
                                },
                                builder: (_, isFav, __) {
                                  final currentSong =
                                      Provider.of<MusicPlayerProvider>(
                                        context,
                                        listen: false,
                                      ).currentSong ??
                                      widget.song;
                                  return Selector2<
                                    MusicPlayerProvider,
                                    SingersManager,
                                    (Song, List<Singer>)
                                  >(
                                    selector:
                                        (_, musicProvider, singerManager) {
                                          final currentSong =
                                              musicProvider.currentSong ??
                                              widget.song;
                                          final singers = singerManager
                                              .findByIds(currentSong.singerIds);
                                          return (currentSong, singers);
                                        },
                                    builder: (_, data, __) {
                                      final currentSong = data.$1;
                                      final singers = data.$2;

                                      return SongInfo(
                                        key: ValueKey(currentSong.id),
                                        song: currentSong,
                                        singers: singers,
                                        isFavorite: isFav,
                                        onFavoriteToggle: _toggleFavorite,
                                      );
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 20),
                              const PlayerControls(),
                              const SizedBox(height: 30),
                              Consumer2<MusicPlayerProvider, SingersManager>(
                                builder: (_, musicProvider, singerManager, __) {
                                  final currentSong =
                                      musicProvider.currentSong ?? widget.song;
                                  final singers = singerManager.findByIds(
                                    currentSong.singerIds,
                                  );
                                  final mainSingerName = singers.isNotEmpty
                                      ? singers.first.stageName
                                      : "Nghệ sĩ";

                                  return SectionCard(
                                    title: "Khám phá $mainSingerName",
                                    content: Row(
                                      children: [
                                        ExtraCard(
                                          text:
                                              "Các bài hát của $mainSingerName",
                                          onTap: () {
                                            if (singers.isNotEmpty) {
                                              context.push(
                                                '/singer/${singers.first.id}',
                                              );
                                            }
                                          },
                                        ),
                                        const SizedBox(width: 10),
                                        ExtraCard(
                                          text: "Tương tự như $mainSingerName",
                                          onTap: () {
                                            if (singers.isNotEmpty) {
                                              context.push(
                                                '/singer/${singers.first.id}',
                                              );
                                            }
                                          },
                                        ),
                                        const SizedBox(width: 10),
                                        ExtraCard(
                                          text:
                                              "Tương tự ${currentSong.songName}",
                                          onTap: () {},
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
                                    onTap: () {},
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
              ],
            ),
          ),
        );
      },
    );
  }
}
