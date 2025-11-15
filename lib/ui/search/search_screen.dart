import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/core/constants.dart';
import 'package:symphony_music_app/managers/categories_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';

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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.blackColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed('search_home'),
        ),
        title: TextField(
          controller: _searchController,
          style: const TextStyle(color: AppColors.textDarkThemeColor),
          decoration: const InputDecoration(
            hintText: 'Tìm kiếm...',
            hintStyle: TextStyle(color: AppColors.textDarkThemeColor),
            border: InputBorder.none,
          ),
        ),
      ),
      body: FutureBuilder(
        future: _fetchFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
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

    return Consumer4<
      SongsManager,
      SingersManager,
      AlbumsManager,
      MusicPlayerProvider
    >(
      builder:
          (
            context,
            songsManager,
            singersManager,
            albumsManager,
            musicProvider,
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
                  const TabBar(
                    labelColor: AppColors.textDarkThemeColor,
                    unselectedLabelColor: AppColors.greyColor,
                    indicatorColor: AppColors.primaryColor,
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
                      child: Consumer2<SongsManager, CategoriesManager>(
                        builder: (context, songsManager, categoriesManager, _) {
                          final allCategoryIds = songsManager
                              .getActiveSongs()
                              .expand((s) => s.categoryIds)
                              .where((id) => id.isNotEmpty)
                              .toSet()
                              .toList();

                          return DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              hint: const Text(
                                "Tất cả danh mục",
                                style: TextStyle(color: Colors.white70),
                              ),
                              value: selectedCategory,
                              dropdownColor: AppColors.blackColor,
                              style: const TextStyle(color: Colors.white),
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
                                    child: Text(catName ?? "Danh mục trống"),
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
                        color: Colors.white,
                      ),
                      onPressed: onSortToggle,
                      tooltip: sortAscending ? "Tăng dần" : "Giảm dần",
                    ),
                  ],
                ),
              ),

              // === DANH SÁCH BÀI HÁT ===
              Expanded(
                child: Consumer2<SongsManager, MusicPlayerProvider>(
                  builder: (context, songsManager, musicProvider, _) {
                    var filtered = songsManager.getActiveSongs().where((s) {
                      final matchesQuery =
                          query.isEmpty ||
                          s.songName.toLowerCase().contains(query) ||
                          s.author.toLowerCase().contains(query);
                      final matchesCategory =
                          selectedCategory == null ||
                          s.categoryIds.contains(selectedCategory);
                      return matchesQuery && matchesCategory;
                    }).toList();

                    filtered.sort(
                      (a, b) => sortAscending
                          ? a.totalListens.compareTo(b.totalListens)
                          : b.totalListens.compareTo(a.totalListens),
                    );

                    return ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final song = filtered[index];
                        final isCurrent =
                            musicProvider.currentSong?.id == song.id;

                        return ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: song.songImgUrl.isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(song.songImgUrl),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              color: Colors.blue[100],
                            ),
                            child: song.songImgUrl.isEmpty
                                ? const Icon(
                                    Icons.music_note,
                                    color: AppColors.primaryColor,
                                  )
                                : (isCurrent && musicProvider.isPlaying)
                                ? Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.volume_up,
                                      color: Colors.white,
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
                                  ? AppColors.primaryColor
                                  : AppColors.textDarkThemeColor,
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
                    onPressed: () {},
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
                    onPressed: () {},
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
                        color: Colors.grey[800],
                        child: const Icon(
                          Icons.person,
                          color: AppColors.textDarkThemeColor,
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
                        color: Colors.grey[800],
                        child: const Icon(
                          Icons.album,
                          color: AppColors.textDarkThemeColor,
                        ),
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
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
