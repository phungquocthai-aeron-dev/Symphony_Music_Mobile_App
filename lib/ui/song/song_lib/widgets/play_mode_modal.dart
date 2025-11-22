import 'package:flutter/material.dart';
import 'package:symphony_music_app/providers/music_player_provider.dart';

void showPlayModeModal(BuildContext context, MusicPlayerProvider provider) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.black87,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context, "Chế độ phát"),

            _buildModeCard(
              children: [
                _buildModeTile(
                  context,
                  provider,
                  label: "Phát tuần tự",
                  icon: Icons.arrow_right_alt,
                  mode: PlayMode.normal,
                ),
                _buildModeTile(
                  context,
                  provider,
                  label: "Lặp lại 1 bài",
                  icon: Icons.repeat_one,
                  mode: PlayMode.repeatOne,
                ),
                _buildModeTile(
                  context,
                  provider,
                  label: "Lặp lại toàn bộ",
                  icon: Icons.repeat,
                  mode: PlayMode.repeatAll,
                ),
                _buildModeTile(
                  context,
                  provider,
                  label: "Phát ngẫu nhiên",
                  icon: Icons.shuffle,
                  mode: PlayMode.shuffle,
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
  const SizedBox(height: 50);
}

void showPlayModeModalinFavorite(
  BuildContext context,
  MusicPlayerProvider provider,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.black87,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context, "Chế độ phát"),

            _buildModeCard(
              children: [
                _buildModeTile(
                  context,
                  provider,
                  label: "Lặp lại 1 bài",
                  icon: Icons.repeat_one,
                  mode: PlayMode.repeatOne,
                ),
                _buildModeTile(
                  context,
                  provider,
                  label: "Lặp lại toàn bộ",
                  icon: Icons.repeat,
                  mode: PlayMode.repeatAll,
                ),
                _buildModeTile(
                  context,
                  provider,
                  label: "Phát ngẫu nhiên",
                  icon: Icons.shuffle,
                  mode: PlayMode.shuffle,
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildHeader(BuildContext context, String title) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}

Widget _buildModeCard({required List<Widget> children}) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xff1E1E1E),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(children: children),
  );
}

Widget _buildModeTile(
  BuildContext context,
  MusicPlayerProvider provider, {
  required String label,
  required IconData icon,
  required PlayMode mode,
}) {
  final isSelected = provider.playMode == mode;

  return InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () {
      provider.setPlayMode(mode);
      Navigator.pop(context);
    },
    child: ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      trailing: isSelected
          ? const Icon(Icons.check, color: Colors.greenAccent)
          : null,
    ),
  );
}
