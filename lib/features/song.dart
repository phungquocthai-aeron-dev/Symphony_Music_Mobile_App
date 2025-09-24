import 'dart:ffi';
import 'package:flutter/material.dart';
import '../models/song.dart';
import 'package:provider/provider.dart';
import '../providers/music_player_provider.dart';

class SongScreen extends StatelessWidget {
  final Song song;

  const SongScreen({Key? key, required this.song}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, child) {
        final current = musicProvider.currentSong ?? song;

        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(current.songName),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 16,
                    ),
                    children: [
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: _buildCover(current),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            current.songName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            current.author,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      Column(
                        children: [
                          Slider(
                            value: musicProvider.progress,
                            onChanged: (value) {
                              final newPosition = Duration(
                                milliseconds:
                                    (value *
                                            musicProvider
                                                .totalDuration
                                                .inMilliseconds)
                                        .toInt(),
                              );
                              musicProvider.seekTo(newPosition);
                            },
                            min: 0,
                            max: 1,
                            activeColor: const Color.fromARGB(255, 24, 80, 125),
                            inactiveColor: Colors.grey.shade700,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  musicProvider.formatDuration(
                                    musicProvider.currentPosition,
                                  ),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                Text(
                                  musicProvider.formatDuration(
                                    musicProvider.totalDuration,
                                  ),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // IconButton(
                          //   icon: Icon(
                          //     Icons.shuffle,
                          //     color: musicProvider.isShuffle
                          //         ? Colors.greenAccent
                          //         : Colors.white,
                          //   ),
                          //   onPressed: musicProvider.toggleShuffle,
                          // ),
                          IconButton(
                            icon: Icon(
                              musicProvider.PlayModeIcon,
                              color: musicProvider.playModeColor,
                            ),
                            onPressed: () {
                              _showPlayMode(context, musicProvider);
                            },
                          ),

                          const SizedBox(width: 10),
                          IconButton(
                            icon: const Icon(
                              Icons.skip_previous,
                              color: Colors.white,
                              size: 40,
                            ),
                            onPressed: musicProvider.previousSong,
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: Icon(
                              musicProvider.isPlaying
                                  ? Icons.pause_circle
                                  : Icons.play_circle,
                              color: Colors.white,
                              size: 70,
                            ),
                            onPressed: musicProvider.togglePlayPause,
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: const Icon(
                              Icons.skip_next,
                              color: Colors.white,
                              size: 40,
                            ),
                            onPressed: musicProvider.nextSong,
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: Icon(
                              Icons.lock_clock,
                              color: musicProvider.isRepeat
                                  ? Colors.greenAccent
                                  : Colors.white,
                            ),
                            onPressed: musicProvider.toggleRepeat,
                          ),
                        ],
                      ),

                      const SizedBox(height: 300),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPlayMode(BuildContext context, MusicPlayerProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(221, 124, 95, 95),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.play_arrow, color: Colors.white),
              title: const Text(
                "Phát tuần tự",
                style: TextStyle(color: Colors.white),
              ),
              trailing: provider.playMode == PlayMode.nomarl
                  ? const Icon(Icons.check, color: Colors.greenAccent)
                  : null,
              onTap: () {
                provider.SetPlayMode(PlayMode.nomarl);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.repeat_one, color: Colors.white),
              title: const Text(
                "Lặp lại 1 bài",
                style: TextStyle(color: Colors.white),
              ),
              trailing: provider.playMode == PlayMode.repeatOne
                  ? const Icon(Icons.check, color: Colors.greenAccent)
                  : null,
              onTap: () {
                provider.SetPlayMode(PlayMode.repeatOne);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.repeat, color: Colors.white),
              title: const Text(
                "Lặp lại toàn bộ",
                style: TextStyle(color: Colors.white),
              ),
              trailing: provider.playMode == PlayMode.repeatAll
                  ? const Icon(Icons.check, color: Colors.greenAccent)
                  : null,
              onTap: () {
                provider.SetPlayMode(PlayMode.repeatAll);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.shuffle, color: Colors.white),
              title: const Text(
                "Phát ngẫu nhiên",
                style: TextStyle(color: Colors.white),
              ),
              trailing: provider.playMode == PlayMode.shuffle
                  ? const Icon(Icons.check, color: Colors.greenAccent)
                  : null,
              onTap: () {
                provider.SetPlayMode(PlayMode.shuffle);
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildCover(Song s) {
    return Image.asset(s.songImg, width: 300, height: 300, fit: BoxFit.cover);
  }
}
