import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import '../../models/playlist.dart';
import '../../providers/playlist_song_provider.dart';

class PlaylistFormScreen extends StatefulWidget {
  final String userId;
  final Playlist? playlist; // optional, nếu có thì là chỉnh sửa

  const PlaylistFormScreen({Key? key, required this.userId, this.playlist})
    : super(key: key);

  @override
  State<PlaylistFormScreen> createState() => _PlaylistFormScreenState();
}

class _PlaylistFormScreenState extends State<PlaylistFormScreen> {
  final _formKey = GlobalKey<FormState>();
  ThemeProvider get theme => context.watch<ThemeProvider>();
  late TextEditingController _nameController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.playlist?.playlistName ?? '',
    );
  }

  Future<void> _savePlaylist() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    final provider = context.read<PlaylistsProvider>();
    try {
      if (widget.playlist == null) {
        // Tạo mới
        final newPlaylist = Playlist(
          id: '', // backend tự sinh id
          playlistName: _nameController.text,
          userId: widget.userId,
          songIds: [],
          createdAt: DateTime.now(),
        );
        await provider.addPlaylist(newPlaylist);
      } else {
        // Chỉnh sửa
        final updatedPlaylist = widget.playlist!.copyWith(
          playlistName: _nameController.text,
        );
        await provider.updatePlaylist(updatedPlaylist);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      print('Error saving playlist: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.playlist != null;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(isEditing ? 'Chỉnh sửa playlist' : 'Tạo playlist mới'),
            backgroundColor: theme.blackColor,
          ),
          backgroundColor: theme.blackColor,
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(color: theme.textPrimary),
                    decoration: InputDecoration(
                      labelText: "Tên playlist",
                      labelStyle: TextStyle(color: theme.textPrimary),
                      filled: true,
                      fillColor: Colors.white12,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Không được để trống'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: isSaving ? null : _savePlaylist,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: Text(
                      isEditing ? 'Cập nhật' : 'Tạo mới',
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
