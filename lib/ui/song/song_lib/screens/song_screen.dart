// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:symphony_music_app/ui/library.dart';
// import 'package:symphony_music_app/models/song.dart';
// import 'package:symphony_music_app/providers/music_player_provider.dart';
// import 'package:symphony_music_app/ui/song/song_lib/widgets/player_controls.dart';
// import 'package:symphony_music_app/ui/song/song_lib/widgets/section_card.dart';
// import 'package:symphony_music_app/ui/song/song_lib/widgets/extra_card.dart';
// import 'package:symphony_music_app/ui/song/song_lib/widgets/song_cover.dart';
// import 'package:symphony_music_app/ui/song/song_lib/widgets/song_info.dart';
// import 'package:symphony_music_app/ui/song/song_lib/widgets/contributors_card.dart';
// import 'package:symphony_music_app/ui/song/song_lib/widgets/artist_intro_card.dart';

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
//                                 return SongCover(song: current);
//                               },
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 20),
//                         Selector<MusicPlayerProvider, Song>(
//                           selector: (_, provider) =>
//                               provider.currentSong ?? song,
//                           builder: (_, current, __) {
//                             return SongInfo(song: current);
//                           },
//                         ),
//                         const SizedBox(height: 20),
//                         const PlayerControls(),
//                         const SizedBox(height: 30),
//                         Selector<MusicPlayerProvider, Song>(
//                           selector: (_, provider) =>
//                               provider.currentSong ?? song,
//                           builder: (_, current, __) {
//                             return SectionCard(
//                               title: "Khám phá ${current.author}",
//                               content: Row(
//                                 children: [
//                                   ExtraCard(
//                                     text: "Các bài hát của ${current.author}",
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) => LibraryScreen(),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                   const SizedBox(width: 10),
//                                   ExtraCard(
//                                     text: "Tương tự như ${current.author}",
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) => LibraryScreen(),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                   const SizedBox(width: 10),
//                                   ExtraCard(
//                                     text: "Tương tự ${current.songName}",
//                                     onTap: () {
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
//                             return ContributorsCard(song: current);
//                           },
//                         ),
//                         const SizedBox(height: 20),
//                         Selector<MusicPlayerProvider, Song>(
//                           selector: (_, provider) =>
//                               provider.currentSong ?? song,
//                           builder: (_, current, __) {
//                             return ArtistIntroCard(
//                               song: current,
//                               onTap: () {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) => LibraryScreen(),
//                                   ),
//                                 );
//                               },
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
// }
