import 'package:flutter/material.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';

void showPlayModeModal(BuildContext context, MusicPlayerProvider provider) {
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
            leading: const Icon(Icons.arrow_right_alt, color: Colors.white),
            title: const Text(
              "Phát tuần tự",
              style: TextStyle(color: Colors.white),
            ),
            trailing: provider.playMode == PlayMode.normal
                ? const Icon(Icons.check, color: Colors.greenAccent)
                : null,
            onTap: () {
              provider.setPlayMode(PlayMode.normal);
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
              provider.setPlayMode(PlayMode.repeatOne);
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
              provider.setPlayMode(PlayMode.repeatAll);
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
              provider.setPlayMode(PlayMode.shuffle);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 120),
        ],
      );
    },
  );
}

void showPlayModeModalinFavorite(
  BuildContext context,
  MusicPlayerProvider provider,
) {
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
            leading: const Icon(Icons.repeat_one, color: Colors.white),
            title: const Text(
              "Lặp lại 1 bài",
              style: TextStyle(color: Colors.white),
            ),
            trailing: provider.playMode == PlayMode.repeatOne
                ? const Icon(Icons.check, color: Colors.greenAccent)
                : null,
            onTap: () {
              provider.setPlayMode(PlayMode.repeatOne);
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
              provider.setPlayMode(PlayMode.repeatAll);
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
              provider.setPlayMode(PlayMode.shuffle);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 120),
        ],
      );
    },
  );
}
