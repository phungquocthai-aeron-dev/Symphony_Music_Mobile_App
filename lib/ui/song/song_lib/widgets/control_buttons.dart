import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/models/playlist.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';
import 'package:symphony_music_app/providers/playlist_song_provider.dart';
import 'package:symphony_music_app/ui/song/song.dart';

class ControlButtons extends StatelessWidget {
  const ControlButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicPlayerProvider>(
      builder: (context, musicProvider, child) {
        final isSongLoaded = musicProvider.currentSong != null;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(
                musicProvider.playModeIcon,
                color: musicProvider.playModeColor,
              ),
              onPressed: () {
                showPlayModeModal(context, musicProvider);
              },
            ),

            const SizedBox(width: 10),

            IconButton(
              icon: const Icon(
                Icons.skip_previous,
                color: Colors.white,
                size: 40,
              ),
              onPressed: isSongLoaded ? musicProvider.previousSong : null,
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
              onPressed: isSongLoaded ? musicProvider.togglePlayPause : null,
            ),
            const SizedBox(width: 10),

            IconButton(
              icon: const Icon(Icons.skip_next, color: Colors.white, size: 40),
              onPressed: isSongLoaded ? musicProvider.nextSong : null,
            ),
            const SizedBox(width: 10),
            IconButton(
              icon: const Icon(
                Icons.queue_music,
                color: Colors.white,
                size: 32,
              ),
              tooltip: "Thêm bài hát vào playlist",
              onPressed: isSongLoaded
                  ? () async {
                      final playlistsProvider = context
                          .read<PlaylistsProvider>();
                      final currentSong = musicProvider.currentSong;
                      if (currentSong == null) return;

                      final selectedPlaylist =
                          await showModalBottomSheet<Playlist>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.black87,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            builder: (context) {
                              final playlists = playlistsProvider.items;
                              return SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.6,
                                child: Column(
                                  children: [
                                    // Header modal
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            "Chọn playlist",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.close,
                                              color: Colors.white,
                                            ),
                                            onPressed: () =>
                                                Navigator.pop(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Divider(color: Colors.white24),
                                    // Danh sách playlist
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: playlists.length,
                                        itemBuilder: (context, index) {
                                          final playlist = playlists[index];
                                          return Card(
                                            color: Colors.grey[900],
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 6,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: ListTile(
                                              leading: const Icon(
                                                Icons.queue_music,
                                                color: Colors.greenAccent,
                                              ),
                                              title: Text(
                                                playlist.playlistName,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              trailing: const Icon(
                                                Icons.arrow_forward_ios,
                                                color: Colors.white70,
                                                size: 16,
                                              ),
                                              onTap: () => Navigator.pop(
                                                context,
                                                playlist,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );

                      if (selectedPlaylist != null) {
                        final success = await playlistsProvider
                            .addSongToPlaylist(selectedPlaylist, currentSong);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? "Đã thêm bài hát vào playlist."
                                  : "Bài hát đã có trong playlist.",
                            ),
                            backgroundColor: success
                                ? Colors.green
                                : Colors.redAccent,
                          ),
                        );
                      }
                    }
                  : null,
            ),
          ],
        );
      },
    );
  }

  PlayMode _getNextPlayMode(PlayMode currentMode) {
    switch (currentMode) {
      case PlayMode.normal:
        return PlayMode.repeatAll;
      case PlayMode.repeatAll:
        return PlayMode.repeatOne;
      case PlayMode.repeatOne:
        return PlayMode.shuffle;
      case PlayMode.shuffle:
        return PlayMode.normal;
    }
  }
}
