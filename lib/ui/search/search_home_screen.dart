import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/categories_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';

class SearchHomeScreen extends StatefulWidget {
  const SearchHomeScreen({super.key});

  @override
  State<SearchHomeScreen> createState() => _SearchHomeScreenState();
}

class _SearchHomeScreenState extends State<SearchHomeScreen> {
  late Future<void> _fetchCategoriesFuture;

  @override
  void initState() {
    super.initState();
    _fetchCategoriesFuture = context
        .read<CategoriesManager>()
        .fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Scaffold(
          backgroundColor: themeProvider.blackColor,
          body: SafeArea(
            child: FutureBuilder(
              future: _fetchCategoriesFuture,
              builder: (ctx, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: themeProvider.whiteColor,
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<CategoriesManager>().fetchCategories(),
                  child: const SearchHomeBody(),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class SearchHomeBody extends StatelessWidget {
  const SearchHomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<CategoriesManager, ThemeProvider>(
      builder: (context, categoriesManager, themeProvider, _) {
        final categories = categoriesManager.categories;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Search Bar ===
              GestureDetector(
                onTap: () {
                  context.goNamed("search_screen");
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: themeProvider.darkGreyColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: themeProvider.lightGreyColor),
                      SizedBox(width: 8),
                      Text(
                        'Bạn muốn nghe gì?',
                        style: TextStyle(
                          color: themeProvider.lightGreyColor,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // === Khám phá ===
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Bài hát mới",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // GestureDetector(
                        //   onTap: () => print("Xem bài hát mới"),
                        //   child: Text(
                        //     "Xem tất cả >",
                        //     style: TextStyle(color: themeProvider.grey),
                        //   ),
                        // ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // === Danh sách bài hát mới nhất ===
                  SizedBox(
                    height: 180,
                    child: Consumer<SongsManager>(
                      builder: (context, songsManager, _) {
                        final newSongs = songsManager.getNewSongs(10);

                        if (newSongs.isEmpty) {
                          return Center(
                            child: Text(
                              "Chưa có bài hát mới",
                              style: TextStyle(
                                color: themeProvider.lightGreyColor,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          itemCount: newSongs.length,
                          itemBuilder: (context, index) {
                            final song = newSongs[index];
                            return RecentItem(
                              imagePath: song.songImgUrl,
                              title: song.songName,
                              onPressed: () {
                                final musicProvider = context
                                    .read<MusicPlayerProvider>();
                                musicProvider.playSong(song);
                                // Navigator.pushNamed(
                                //   context,
                                //   '/song',
                                //   arguments: song,
                                // );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // === Danh mục ===
              const Text(
                "Danh mục",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              if (categories.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      "Không có danh mục nào.",
                      style: TextStyle(color: themeProvider.lightGreyColor),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: categories.map((category) {
                    final color = _getColorFromIndex(
                      categories.indexOf(category),
                    );
                    return _buildBox(category.categoryName, color, () {
                      context.goNamed(
                        'search_screen',
                        extra: {'selectedCategoryId': category.id},
                      );
                    });
                  }).toList(),
                ),

              const SizedBox(height: 32),

              // === Gợi ý ===
              // const Text(
              //   "Gợi ý cho bạn",
              //   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              // ),
              // const SizedBox(height: 16),
              // _buildBox("Top Hits 2025", themeProvider.redAccent, () {}),
              const SizedBox(height: 52),
            ],
          ),
        );
      },
    );
  }

  // === Màu ngẫu nhiên đẹp ===
  Color _getColorFromIndex(int index) {
    const colors = [
      Colors.pink,
      Colors.teal,
      Colors.deepPurple,
      Colors.purpleAccent,
      Colors.green,
      Colors.orange,
      Colors.indigo,
      Colors.blueGrey,
      Colors.redAccent,
      Colors.amber,
      Colors.cyan,
      Colors.lime,
    ];
    return colors[index % colors.length];
  }

  Widget _buildBox(String text, Color color, VoidCallback onTap) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 150,
            height: 80,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }
}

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
                          color: Colors.grey[800],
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
                  maxLines: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
