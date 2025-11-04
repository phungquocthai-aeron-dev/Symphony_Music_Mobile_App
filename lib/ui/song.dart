// import 'package:flutter/material.dart';
// import 'package:symphony_music_app/ui/library.dart';
// import '../models/song.dart';
// import 'package:provider/provider.dart';
// import '../providers/music_player_provider.dart';

// class SongScreen extends StatelessWidget {
//   final Song song;

//   const SongScreen({Key? key, required this.song}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider.value(
//       value: Provider.of<MusicPlayerProvider>(context, listen: false),
//       child: Scaffold(
//         backgroundColor: Colors.black,
//         extendBodyBehindAppBar: true,
//         body: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [Color(0xFF4E52CA), Colors.black],
//             ),
//           ),

//           child: CustomScrollView(
//             slivers: [
//               SliverAppBar(
//                 floating: true,
//                 snap: false,
//                 backgroundColor: Colors.transparent,
//                 elevation: 0,
//                 toolbarHeight: 50,
//                 automaticallyImplyLeading: false,
//                 leading: IconButton(
//                   onPressed: () {
//                     Navigator.pop(context);
//                   },
//                   icon: const Icon(
//                     Icons.keyboard_arrow_down,
//                     color: Colors.white,
//                     size: 30,
//                   ),
//                 ),

//                 centerTitle: true,
//                 title: Selector<MusicPlayerProvider, Song>(
//                   selector: (_, provider) => provider.currentSong ?? song,
//                   builder: (_, current, __) {
//                     return Text(
//                       current.songName,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     );
//                   },
//                 ),
//               ),

//               SliverToBoxAdapter(
//                 child: SafeArea(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(
//                       vertical: 20,
//                       horizontal: 16,
//                     ),
//                     child: Column(
//                       children: [
//                         Center(
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(10),
//                             child: Selector<MusicPlayerProvider, Song>(
//                               selector: (_, provider) =>
//                                   provider.currentSong ?? song,
//                               builder: (_, current, __) {
//                                 return _buildCover(current);
//                               },
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 20),
//                         Selector<MusicPlayerProvider, Song>(
//                           selector: (_, provider) =>
//                               provider.currentSong ?? song,
//                           builder: (_, current, __) {
//                             return Column(
//                               children: [
//                                 Text(
//                                   current.songName,
//                                   textAlign: TextAlign.center,
//                                   style: const TextStyle(
//                                     fontSize: 20,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 6),
//                                 Text(
//                                   current.author,
//                                   style: const TextStyle(
//                                     fontSize: 15,
//                                     color: Colors.grey,
//                                   ),
//                                 ),
//                               ],
//                             );
//                           },
//                         ),

//                         const SizedBox(height: 20),
//                         const _optimizationSection(),
//                         const SizedBox(height: 30),
//                         Selector<MusicPlayerProvider, Song>(
//                           selector: (_, provider) =>
//                               provider.currentSong ?? song,
//                           builder: (_, current, __) {
//                             return _sectionCard(
//                               title: "Khám phá ${current.author}",
//                               content: Row(
//                                 children: [
//                                   _extraCard(
//                                     "Các bài hát của ${current.author}",
//                                     () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) => LibraryScreen(),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                   const SizedBox(width: 10),
//                                   _extraCard(
//                                     "Tương tự như ${current.author}",
//                                     () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) => LibraryScreen(),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                   const SizedBox(width: 10),
//                                   _extraCard(
//                                     "Tương tự ${current.songName}",
//                                     () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) => LibraryScreen(),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                 ],
//                               ),
//                             );
//                           },
//                         ),

//                         const SizedBox(height: 20),
//                         Selector<MusicPlayerProvider, Song>(
//                           selector: (_, provider) =>
//                               provider.currentSong ?? song,
//                           builder: (_, current, __) {
//                             return Card(
//                               color: Colors.grey.shade900,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(16),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     const Text(
//                                       "Người tham gia thực hiện",
//                                       style: TextStyle(
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.white,
//                                       ),
//                                     ),

//                                     const SizedBox(height: 16),
//                                     Row(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.center,
//                                       children: [
//                                         Expanded(
//                                           child: Column(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.start,
//                                             children: [
//                                               const Text(
//                                                 "Ca sĩ chính",
//                                                 style: TextStyle(
//                                                   fontSize: 15,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: Colors.white,
//                                                 ),
//                                               ),

//                                               const SizedBox(height: 4),
//                                               Text(
//                                                 current.author,
//                                                 style: const TextStyle(
//                                                   fontSize: 13,
//                                                   color: Colors.white70,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         OutlinedButton(
//                                           onPressed: () {
//                                             // nut theo doi
//                                           },
//                                           style: OutlinedButton.styleFrom(
//                                             side: const BorderSide(
//                                               color: Colors.white54,
//                                             ),
//                                             shape: RoundedRectangleBorder(
//                                               borderRadius:
//                                                   BorderRadius.circular(20),
//                                             ),
//                                             padding: const EdgeInsets.symmetric(
//                                               horizontal: 12,
//                                               vertical: 8,
//                                             ),
//                                           ),
//                                           child: const Text(
//                                             "Đang theo dõi",
//                                             style: TextStyle(
//                                               fontSize: 13,
//                                               color: Colors.white,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(height: 12),
//                                     Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         const SizedBox(height: 8),
//                                         const Text(
//                                           "Nhà sản xuất",
//                                           style: TextStyle(
//                                             fontSize: 15,
//                                             fontWeight: FontWeight.w500,
//                                             color: Colors.white,
//                                           ),
//                                         ),

//                                         const SizedBox(height: 4),
//                                         Text(
//                                           current.author,
//                                           style: const TextStyle(
//                                             fontSize: 13,
//                                             color: Colors.white70,
//                                           ),
//                                         ),

//                                         const SizedBox(height: 12),
//                                         const Text(
//                                           "??????",
//                                           style: TextStyle(
//                                             fontSize: 15,
//                                             fontWeight: FontWeight.w500,
//                                             color: Colors.white,
//                                           ),
//                                         ),

//                                         const SizedBox(height: 4),
//                                         const Text(
//                                           "??????",
//                                           style: TextStyle(
//                                             fontSize: 13,
//                                             color: Colors.white70,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),

//                         const SizedBox(height: 20),
//                         Selector<MusicPlayerProvider, Song>(
//                           selector: (_, provider) =>
//                               provider.currentSong ?? song,
//                           builder: (_, current, __) {
//                             return InkWell(
//                               onTap: () {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) => LibraryScreen(),
//                                   ),
//                                 );
//                               },
//                               borderRadius: BorderRadius.circular(12),
//                               child: Card(
//                                 color: Colors.grey.shade900,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 clipBehavior: Clip.antiAlias,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Stack(
//                                       children: [
//                                         ClipRRect(
//                                           child: Image.asset(
//                                             current.songImg,
//                                             width: double.infinity,
//                                             height: 180,
//                                             fit: BoxFit.cover,
//                                           ),
//                                         ),
//                                         const Positioned(
//                                           left: 12,
//                                           top: 12,
//                                           child: Text(
//                                             "Giới thiệu về nghệ sĩ",
//                                             style: TextStyle(
//                                               fontSize: 18,
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.white,
//                                               shadows: [
//                                                 Shadow(
//                                                   color: Colors.black54,
//                                                   offset: Offset(1, 1),
//                                                   blurRadius: 3,
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),

//                                     Padding(
//                                       padding: const EdgeInsets.all(16),
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Row(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.start,
//                                             children: [
//                                               Expanded(
//                                                 child: Row(
//                                                   children: [
//                                                     Text(
//                                                       current.author,
//                                                       style: const TextStyle(
//                                                         fontSize: 18,
//                                                         fontWeight:
//                                                             FontWeight.w600,
//                                                         color: Colors.white,
//                                                       ),
//                                                     ),
//                                                     const SizedBox(width: 6),
//                                                     const Icon(
//                                                       Icons.verified,
//                                                       color: Colors.blue,
//                                                       size: 18,
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               OutlinedButton(
//                                                 onPressed: () {
//                                                   // nút theo dõi
//                                                 },
//                                                 style: OutlinedButton.styleFrom(
//                                                   side: const BorderSide(
//                                                     color: Colors.white54,
//                                                   ),
//                                                   shape: RoundedRectangleBorder(
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                           20,
//                                                         ),
//                                                   ),
//                                                   padding:
//                                                       const EdgeInsets.symmetric(
//                                                         horizontal: 12,
//                                                         vertical: 8,
//                                                       ),
//                                                 ),
//                                                 child: const Text(
//                                                   "Đang theo dõi",
//                                                   style: TextStyle(
//                                                     fontSize: 13,
//                                                     color: Colors.white,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                           const SizedBox(height: 6),
//                                           const Text(
//                                             "????? người nghe hằng tháng",
//                                             style: TextStyle(
//                                               fontSize: 13,
//                                               color: Colors.white70,
//                                             ),
//                                           ),
//                                           const SizedBox(height: 12),
//                                           Text.rich(
//                                             TextSpan(
//                                               text:
//                                                   "${current.author}, thêm database ",
//                                               style: const TextStyle(
//                                                 color: Colors.white70,
//                                                 fontSize: 14,
//                                               ),
//                                               children: const [
//                                                 TextSpan(
//                                                   text: " xem thêm",
//                                                   style: TextStyle(
//                                                     color: Colors.white,
//                                                     fontWeight: FontWeight.w600,
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                         const SizedBox(height: 300),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _sectionCard({required String title, required Widget content}) {
//     return Container(
//       margin: const EdgeInsets.only(top: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade900,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 12),
//           content,
//         ],
//       ),
//     );
//   }

//   Widget _extraCard(String s, VoidCallback onTap) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: Container(
//         width: 100,
//         height: 160,
//         decoration: BoxDecoration(
//           color: Colors.grey.shade800,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Center(
//           child: Text(
//             s,
//             style: const TextStyle(color: Colors.white, fontSize: 14),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCover(Song s) {
//     return Image.asset(s.songImg, width: 350, height: 350, fit: BoxFit.cover);
//   }
// }

// class _optimizationSection extends StatelessWidget {
//   const _optimizationSection();

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<MusicPlayerProvider>(
//       builder: (context, musicProvider, child) {
//         return Column(
//           children: [
//             SliderTheme(
//               data: SliderTheme.of(context).copyWith(
//                 trackHeight: 2.5,
//                 thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
//                 overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
//               ),
//               child: Slider(
//                 value: musicProvider.progress,
//                 onChanged: (value) {
//                   final newPosition = Duration(
//                     milliseconds:
//                         (value * musicProvider.totalDuration.inMilliseconds)
//                             .toInt(),
//                   );
//                   musicProvider.seekTo(newPosition);
//                 },
//                 min: 0,
//                 max: 1,
//                 activeColor: Colors.white,
//                 inactiveColor: Colors.grey.shade700,
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     musicProvider.formatDuration(musicProvider.currentPosition),
//                     style: const TextStyle(color: Colors.white70),
//                   ),
//                   Text(
//                     musicProvider.formatDuration(musicProvider.totalDuration),
//                     style: const TextStyle(color: Colors.white70),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 IconButton(
//                   icon: Icon(
//                     musicProvider.PlayModeIcon,
//                     color: musicProvider.playModeColor,
//                   ),
//                   onPressed: () {
//                     _showPlayMode(context, musicProvider);
//                   },
//                 ),
//                 const SizedBox(width: 10),
//                 IconButton(
//                   icon: const Icon(
//                     Icons.skip_previous,
//                     color: Colors.white,
//                     size: 40,
//                   ),
//                   onPressed: musicProvider.previousSong,
//                 ),
//                 const SizedBox(width: 10),
//                 IconButton(
//                   icon: Icon(
//                     musicProvider.isPlaying
//                         ? Icons.pause_circle
//                         : Icons.play_circle,
//                     color: Colors.white,
//                     size: 70,
//                   ),
//                   onPressed: musicProvider.togglePlayPause,
//                 ),
//                 const SizedBox(width: 10),
//                 IconButton(
//                   icon: const Icon(
//                     Icons.skip_next,
//                     color: Colors.white,
//                     size: 40,
//                   ),
//                   onPressed: musicProvider.nextSong,
//                 ),
//                 const SizedBox(width: 10),
//                 IconButton(
//                   icon: Icon(
//                     Icons.lock_clock,
//                     color: musicProvider.isRepeat
//                         ? Colors.greenAccent
//                         : Colors.white,
//                   ),
//                   onPressed: musicProvider.toggleRepeat,
//                 ),
//               ],
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showPlayMode(BuildContext context, MusicPlayerProvider provider) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: const Color.fromARGB(221, 124, 95, 95),
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (_) {
//         return Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ListTile(
//               leading: const Icon(Icons.play_arrow, color: Colors.white),
//               title: const Text(
//                 "Phát tuần tự",
//                 style: TextStyle(color: Colors.white),
//               ),
//               trailing: provider.playMode == PlayMode.nomarl
//                   ? const Icon(Icons.check, color: Colors.greenAccent)
//                   : null,
//               onTap: () {
//                 provider.SetPlayMode(PlayMode.nomarl);
//                 Navigator.pop(context);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.repeat_one, color: Colors.white),
//               title: const Text(
//                 "Lặp lại 1 bài",
//                 style: TextStyle(color: Colors.white),
//               ),
//               trailing: provider.playMode == PlayMode.repeatOne
//                   ? const Icon(Icons.check, color: Colors.greenAccent)
//                   : null,
//               onTap: () {
//                 provider.SetPlayMode(PlayMode.repeatOne);
//                 Navigator.pop(context);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.repeat, color: Colors.white),
//               title: const Text(
//                 "Lặp lại toàn bộ",
//                 style: TextStyle(color: Colors.white),
//               ),
//               trailing: provider.playMode == PlayMode.repeatAll
//                   ? const Icon(Icons.check, color: Colors.greenAccent)
//                   : null,
//               onTap: () {
//                 provider.SetPlayMode(PlayMode.repeatAll);
//                 Navigator.pop(context);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.shuffle, color: Colors.white),
//               title: const Text(
//                 "Phát ngẫu nhiên",
//                 style: TextStyle(color: Colors.white),
//               ),
//               trailing: provider.playMode == PlayMode.shuffle
//                   ? const Icon(Icons.check, color: Colors.greenAccent)
//                   : null,
//               onTap: () {
//                 provider.SetPlayMode(PlayMode.shuffle);
//                 Navigator.pop(context);
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
