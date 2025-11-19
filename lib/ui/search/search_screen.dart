import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/categories_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late Future<void> _fetchFuture;
  final TextEditingController _searchController = TextEditingController();

  String? _selectedCategory;
  bool _sortAscending = false;

  @override
  void initState() {
    super.initState();
    _fetchFuture = _fetchAllData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final extra = GoRouterState.of(context).extra;

      if (extra is Map && extra['selectedCategoryId'] != null) {
        setState(() {
          _selectedCategory = extra['selectedCategoryId'];
        });
      }
    });
    _searchController.addListener(() => setState(() {}));
  }

  Future<void> _fetchAllData() async {
    final songs = context.read<SongsManager>();
    final singers = context.read<SingersManager>();
    final albums = context.read<AlbumsManager>();

    await Future.wait([
      songs.fetchSongs(),
      singers.fetchSingers(),
      albums.fetchAlbums(),
    ]);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: themeProvider.blackColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.goNamed('search_home'),
            ),
            title: TextField(
              controller: _searchController,
              style: TextStyle(color: themeProvider.textPrimary),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm...',
                hintStyle: TextStyle(color: themeProvider.textPrimary),
                border: InputBorder.none,
              ),
            ),
          ),
          body: FutureBuilder(
            future: _fetchFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(
                    color: themeProvider.whiteColor,
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: _fetchAllData,
                child: SearchResultsBody(
                  controller: _searchController,
                  selectedCategory: _selectedCategory,
                  sortAscending: _sortAscending,
                  onCategoryChanged: (value) =>
                      setState(() => _selectedCategory = value),
                  onSortToggle: () =>
                      setState(() => _sortAscending = !_sortAscending),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// =================== KẾT QUẢ TÌM KIẾM ===================
class SearchResultsBody extends StatelessWidget {
  final TextEditingController controller;
  final String? selectedCategory;
  final bool sortAscending;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback onSortToggle;

  const SearchResultsBody({
    super.key,
    required this.controller,
    required this.selectedCategory,
    required this.sortAscending,
    required this.onCategoryChanged,
    required this.onSortToggle,
  });

  @override
  Widget build(BuildContext context) {
    final query = controller.text.toLowerCase().trim();

    return Consumer5<
      SongsManager,
      SingersManager,
      AlbumsManager,
      MusicPlayerProvider,
      ThemeProvider
    >(
      builder:
          (
            context,
            songsManager,
            singersManager,
            albumsManager,
            musicProvider,
            themeProvider,
            _,
          ) {
            // Lọc dữ liệu theo từ khóa
            final filteredSongs = songsManager.filterSongsByNameOrSinger(query);
            final filteredSingers = singersManager.filterSingersByName(query);
            final filteredAlbums = albumsManager.findAlbumsByNameActive(query);

            return DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  TabBar(
                    labelColor: themeProvider.textPrimary,
                    unselectedLabelColor: themeProvider.lightGreyColor,
                    indicatorColor: themeProvider.primaryColor,
                    tabs: [
                      Tab(text: 'Bài hát'),
                      Tab(text: 'Ca sĩ'),
                      Tab(text: 'Album'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // === TAB BÀI HÁT ===
                        SongsTab(
                          songs: filteredSongs,
                          query: query,
                          selectedCategory: selectedCategory,
                          sortAscending: sortAscending,
                          onCategoryChanged: onCategoryChanged,
                          onSortToggle: onSortToggle,
                        ),

                        // === TAB CA SĨ ===
                        SingersTab(singers: filteredSingers),

                        // === TAB ALBUM ===
                        AlbumsTab(albums: filteredAlbums),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
    );
  }
}

// =================== TAB BÀI HÁT ===================
class SongsTab extends StatelessWidget {
  final List<dynamic> songs;
  final String query;
  final String? selectedCategory;
  final bool sortAscending;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback onSortToggle;

  const SongsTab({
    super.key,
    required this.songs,
    required this.query,
    required this.selectedCategory,
    required this.sortAscending,
    required this.onCategoryChanged,
    required this.onSortToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return songs.isEmpty
            ? const Center(child: Text("Không có bài hát"))
            : Column(
                children: [
                  // === BỘ LỌC + SẮP XẾP ===
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child:
                              Consumer3<
                                SongsManager,
                                CategoriesManager,
                                ThemeProvider
                              >(
                                builder:
                                    (
                                      context,
                                      songsManager,
                                      categoriesManager,
                                      themeProvider,
                                      _,
                                    ) {
                                      final allCategoryIds = songsManager
                                          .getActiveSongs()
                                          .expand((s) => s.categoryIds)
                                          .where((id) => id.isNotEmpty)
                                          .toSet()
                                          .toList();

                                      return DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          isExpanded: true,
                                          hint: Text(
                                            "Tất cả danh mục",
                                            style: TextStyle(
                                              color: themeProvider.textPrimary,
                                            ),
                                          ),
                                          value: selectedCategory,
                                          dropdownColor:
                                              themeProvider.blackColor,
                                          style: TextStyle(
                                            color: themeProvider.whiteColor,
                                          ),
                                          items: [
                                            const DropdownMenuItem(
                                              value: null,
                                              child: Text("Tất cả danh mục"),
                                            ),
                                            ...allCategoryIds.map((catId) {
                                              final catName = categoriesManager
                                                  .getCategoryNameById(catId);
                                              return DropdownMenuItem(
                                                value: catId,
                                                child: Text(
                                                  catName ?? "Danh mục trống",
                                                ),
                                              );
                                            }),
                                          ],
                                          onChanged: onCategoryChanged,
                                        ),
                                      );
                                    },
                              ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          icon: Icon(
                            sortAscending
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: themeProvider.whiteColor,
                          ),
                          onPressed: onSortToggle,
                          tooltip: sortAscending ? "Tăng dần" : "Giảm dần",
                        ),
                      ],
                    ),
                  ),

                  // === DANH SÁCH BÀI HÁT ===
                  Expanded(
                    child:
                        Consumer3<
                          SongsManager,
                          MusicPlayerProvider,
                          ThemeProvider
                        >(
                          builder:
                              (
                                context,
                                songsManager,
                                musicProvider,
                                themeProvider,
                                _,
                              ) {
                                var filtered = songsManager
                                    .getActiveSongs()
                                    .where((s) {
                                      final matchesQuery =
                                          query.isEmpty ||
                                          s.songName.toLowerCase().contains(
                                            query,
                                          ) ||
                                          s.author.toLowerCase().contains(
                                            query,
                                          );
                                      final matchesCategory =
                                          selectedCategory == null ||
                                          s.categoryIds.contains(
                                            selectedCategory,
                                          );
                                      return matchesQuery && matchesCategory;
                                    })
                                    .toList();

                                filtered.sort(
                                  (a, b) => sortAscending
                                      ? a.totalListens.compareTo(b.totalListens)
                                      : b.totalListens.compareTo(
                                          a.totalListens,
                                        ),
                                );

                                return ListView.builder(
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final song = filtered[index];
                                    final isCurrent =
                                        musicProvider.currentSong?.id ==
                                        song.id;

                                    return ListTile(
                                      leading: Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          image: song.songImgUrl.isNotEmpty
                                              ? DecorationImage(
                                                  image: NetworkImage(
                                                    song.songImgUrl,
                                                  ),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                          color: themeProvider.primaryColor,
                                        ),
                                        child: song.songImgUrl.isEmpty
                                            ? Icon(
                                                Icons.music_note,
                                                color:
                                                    themeProvider.primaryColor,
                                              )
                                            : (isCurrent &&
                                                  musicProvider.isPlaying)
                                            ? Container(
                                                decoration: BoxDecoration(
                                                  color: themeProvider
                                                      .blackColor
                                                      .withOpacity(0.5),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  Icons.volume_up,
                                                  color:
                                                      themeProvider.whiteColor,
                                                ),
                                              )
                                            : null,
                                      ),
                                      title: Text(
                                        song.songName,
                                        style: TextStyle(
                                          fontWeight: isCurrent
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: isCurrent
                                              ? themeProvider.primaryColor
                                              : themeProvider.textPrimary,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(song.author),
                                          Text(
                                            '${song.totalListens} lượt nghe',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  themeProvider.lightGreyColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: Icon(
                                        isCurrent && musicProvider.isPlaying
                                            ? Icons.pause
                                            : Icons.play_arrow,
                                      ),
                                      onTap: () {
                                        if (isCurrent) {
                                          musicProvider.togglePlayPause();
                                        } else {
                                          musicProvider.playSong(song);
                                        }
                                      },
                                    );
                                  },
                                );
                              },
                        ),
                  ),
                ],
              );
      },
    );
  }
}

// =================== TAB CA SĨ ===================
class SingersTab extends StatelessWidget {
  final List<dynamic> singers;

  const SingersTab({super.key, required this.singers});

  @override
  Widget build(BuildContext context) {
    return singers.isEmpty
        ? const Center(child: Text("Không có ca sĩ"))
        : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                ),
                itemCount: singers.length,
                itemBuilder: (context, index) {
                  final singer = singers[index];
                  return RecentItem(
                    imagePath: singer.avatarUrl,
                    title: singer.stageName,
                    circle: true,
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
          );
  }
}

// =================== TAB ALBUM ===================
class AlbumsTab extends StatelessWidget {
  final List<dynamic> albums;

  const AlbumsTab({super.key, required this.albums});

  @override
  Widget build(BuildContext context) {
    return albums.isEmpty
        ? const Center(child: Text("Không có album"))
        : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.8,
                ),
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
          );
  }
}

// =================== RECENT ITEM ===================
class RecentItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final bool? circle;
  final VoidCallback? onPressed;

  const RecentItem({
    super.key,
    required this.imagePath,
    required this.title,
    this.circle,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return GestureDetector(
          onTap: onPressed,
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                circle == true
                    ? ClipOval(
                        child: Image.network(
                          imagePath,
                          height: 105,
                          width: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 120,
                            width: 120,
                            color: themeProvider.lightGreyColor,
                            child: Icon(
                              Icons.person,
                              color: themeProvider.textPrimary,
                            ),
                          ),
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          imagePath,
                          height: 120,
                          width: 140,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 120,
                            width: 140,
                            color: themeProvider.lightGreyColor,
                            child: Icon(
                              Icons.album,
                              color: themeProvider.textPrimary,
                            ),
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
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
