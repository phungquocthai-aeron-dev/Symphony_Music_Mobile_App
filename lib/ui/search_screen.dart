// import 'package:flutter/material.dart';
// import 'package:symphony_music_app/core/constants.dart';
// import 'package:provider/provider.dart';
// import '../providers/music_player_provider.dart';

// class SearchScreen extends StatefulWidget {
//   const SearchScreen({super.key});

//   @override
//   State<SearchScreen> createState() => _SearchScreenState();
// }

// class _SearchScreenState extends State<SearchScreen> {
//   final TextEditingController _controller = TextEditingController();
//   final FocusNode _focusNode = FocusNode();
//   bool _showTabs = false;

//   @override
//   void initState() {
//     super.initState();
//     Future.delayed(const Duration(milliseconds: 300), () {
//       FocusScope.of(context).requestFocus(_focusNode);
//     });

//     // Khi thay đổi text => hiện Tab
//     _controller.addListener(() {
//       setState(() {
//         _showTabs = _controller.text.isNotEmpty;
//       });
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<MusicPlayerProvider>(
//       builder: (context, musicProvider, child) {
//         final topSongs = musicProvider.getTopSongs(5);
//         return Scaffold(
//           appBar: AppBar(
//             backgroundColor: AppColors.blackColor,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back),
//               onPressed: () => Navigator.pop(context),
//             ),
//             title: TextField(
//               controller: _controller,
//               focusNode: _focusNode,
//               style: const TextStyle(color: AppColors.textDarkThemeColor),
//               decoration: const InputDecoration(
//                 hintText: 'Tìm kiếm',
//                 hintStyle: TextStyle(color: AppColors.textDarkThemeColor),
//                 border: InputBorder.none,
//               ),
//             ),
//           ),

//           body: _showTabs
//               ? DefaultTabController(
//                   length: 3,
//                   child: Column(
//                     children: [
//                       const TabBar(
//                         labelColor: AppColors.textDarkThemeColor,
//                         unselectedLabelColor: AppColors.greyColor,
//                         indicatorColor: AppColors.primaryColor,
//                         tabs: [
//                           Tab(text: 'Bài hát'),
//                           Tab(text: 'Ca sĩ'),
//                           Tab(text: 'Album'),
//                         ],
//                       ),
//                       Expanded(
//                         child: TabBarView(
//                           children: [
//                             // ---------------- Tab bài hát -----------------
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Expanded(
//                                   child: ListView.builder(
//                                     itemCount: musicProvider.playlist.length,
//                                     itemBuilder: (context, index) {
//                                       final song =
//                                           musicProvider.playlist[index];
//                                       final isCurrentSong =
//                                           musicProvider.currentSong?.songId ==
//                                           song.songId;

//                                       return ListTile(
//                                         leading: Container(
//                                           width: 50,
//                                           height: 50,
//                                           decoration: BoxDecoration(
//                                             borderRadius: BorderRadius.circular(
//                                               8,
//                                             ),
//                                             image: song.songImg.isNotEmpty
//                                                 ? DecorationImage(
//                                                     image: AssetImage(
//                                                       song.songImg,
//                                                     ),
//                                                     fit: BoxFit.cover,
//                                                     onError: (_, __) {},
//                                                   )
//                                                 : null,
//                                             color: Colors.blue[100],
//                                           ),
//                                           child: song.songImg.isEmpty
//                                               ? Icon(
//                                                   Icons.music_note,
//                                                   color: AppColors.primaryColor,
//                                                 )
//                                               : (isCurrentSong &&
//                                                     musicProvider.isPlaying)
//                                               ? Container(
//                                                   decoration: BoxDecoration(
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                           8,
//                                                         ),
//                                                   ),
//                                                   child: Icon(
//                                                     Icons.volume_up,
//                                                     color: Colors.white,
//                                                   ),
//                                                 )
//                                               : null,
//                                         ),
//                                         title: GestureDetector(
//                                           onTap: () {
//                                             // Truyền song vào arguments
//                                             musicProvider.playSong(song);
//                                             Navigator.pushNamed(
//                                               context,
//                                               '/song',
//                                               arguments: song,
//                                             );
//                                           },
//                                           child: Text(
//                                             song.songName,
//                                             style: TextStyle(
//                                               fontWeight: isCurrentSong
//                                                   ? FontWeight.bold
//                                                   : FontWeight.normal,
//                                               color: isCurrentSong
//                                                   ? AppColors.primaryColor
//                                                   : AppColors
//                                                         .textDarkThemeColor,
//                                             ),
//                                           ),
//                                         ),
//                                         subtitle: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Text(song.author),
//                                             Text(
//                                               '${song.totalListens} lượt nghe',
//                                               style: TextStyle(
//                                                 fontSize: 12,
//                                                 color: Colors.grey[600],
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         trailing: Icon(
//                                           isCurrentSong &&
//                                                   musicProvider.isPlaying
//                                               ? Icons.pause
//                                               : Icons.play_arrow,
//                                         ),
//                                         onTap: () {
//                                           if (isCurrentSong) {
//                                             musicProvider.togglePlayPause();
//                                           } else {
//                                             musicProvider.playSong(song);
//                                           }
//                                         },
//                                       );
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             // -------------------------------------------------,

//                             // ---------------- Tab ca sĩ ------------------------
//                             SingleChildScrollView(
//                               child: Center(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   children: [
//                                     Padding(
//                                       padding: const EdgeInsets.symmetric(
//                                         vertical: 16,
//                                         horizontal: 24,
//                                       ),
//                                       child: GridView.builder(
//                                         shrinkWrap: true,
//                                         physics:
//                                             const NeverScrollableScrollPhysics(), // để cuộn chung với SingleChildScrollView
//                                         gridDelegate:
//                                             const SliverGridDelegateWithFixedCrossAxisCount(
//                                               crossAxisCount: 2,
//                                               crossAxisSpacing:
//                                                   0, // khoảng cách ngang giữa 2 item
//                                               mainAxisSpacing:
//                                                   0, // khoảng cách dọc giữa 2 hàng
//                                             ),
//                                         itemCount: topSongs.length,
//                                         itemBuilder: (context, index) {
//                                           final item = topSongs[index];
//                                           return RecentItem(
//                                             imagePath: item.songImg,
//                                             title: item.songName,
//                                             circle: true,
//                                             onPressed: () {
//                                               musicProvider.playSong(item);
//                                               Navigator.pushNamed(
//                                                 context,
//                                                 '/song',
//                                                 arguments: item,
//                                               );
//                                             },
//                                           );
//                                         },
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             // -------------------------------------------

//                             // ------------------Tab Albums -----------------
//                             SingleChildScrollView(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: [
//                                   Padding(
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 16,
//                                       vertical: 12,
//                                     ),
//                                     child: GridView.builder(
//                                       shrinkWrap: true,
//                                       physics:
//                                           const NeverScrollableScrollPhysics(), // để cuộn chung với SingleChildScrollView
//                                       gridDelegate:
//                                           const SliverGridDelegateWithFixedCrossAxisCount(
//                                             crossAxisCount: 2,
//                                             crossAxisSpacing:
//                                                 0, // khoảng cách ngang giữa 2 item
//                                             mainAxisSpacing:
//                                                 0, // khoảng cách dọc giữa 2 hàng
//                                           ),
//                                       itemCount: topSongs.length,
//                                       itemBuilder: (context, index) {
//                                         final item = topSongs[index];
//                                         return RecentItem(
//                                           imagePath: item.songImg,
//                                           title: item.songName,
//                                           onPressed: () {
//                                             musicProvider.playSong(item);
//                                             Navigator.pushNamed(
//                                               context,
//                                               '/song',
//                                               arguments: item,
//                                             );
//                                           },
//                                         );
//                                       },
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             // ------------------------------------------
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//               : const Center(
//                   child: Text(
//                     'Tìm kiếm bài hát, ca sĩ và các album',
//                     style: TextStyle(color: AppColors.textDarkThemeColor),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//         );
//       },
//     );
//   }

//   // Widget _buildSongsList() {
//   //   return ListView.builder(
//   //     itemCount: 10,
//   //     itemBuilder: (context, index) {
//   //       return ListTile(
//   //         leading: const Icon(Icons.music_note),
//   //         title: Text('Bài hát ${index + 1}'),
//   //       );
//   //     },
//   //   );
//   // }

//   // Widget _buildArtistsList() {
//   //   return ListView.builder(
//   //     itemCount: 6,
//   //     itemBuilder: (context, index) {
//   //       return ListTile(
//   //         leading: const Icon(Icons.person),
//   //         title: Text('Ca sĩ ${index + 1}'),
//   //       );
//   //     },
//   //   );
//   // }

//   // Widget _buildAlbumsList() {
//   //   return ListView.builder(
//   //     itemCount: 4,
//   //     itemBuilder: (context, index) {
//   //       return ListTile(
//   //         leading: const Icon(Icons.album),
//   //         title: Text('Album ${index + 1}'),
//   //       );
//   //     },
//   //   );
//   // }
// }

// class RecentItem extends StatelessWidget {
//   final String imagePath;
//   final String title;
//   final bool? circle;
//   final void Function()? onPressed;

//   const RecentItem({
//     super.key,
//     required this.imagePath,
//     required this.title,
//     this.circle,
//     this.onPressed,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         width: 140,
//         margin: const EdgeInsets.only(right: 16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             /// Ảnh
//             circle != null
//                 ? ClipOval(
//                     child: Image.asset(
//                       imagePath,
//                       height: 120,
//                       width: 120,
//                       fit: BoxFit.cover,
//                     ),
//                   )
//                 : ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: Image.asset(
//                       imagePath,
//                       height: 120,
//                       width: 140,
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//             const SizedBox(height: 8),

//             /// Tiêu đề
//             Text(
//               title,
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
