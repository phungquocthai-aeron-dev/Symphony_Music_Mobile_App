import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import '../../models/song.dart';
import 'package:image_picker/image_picker.dart';

class EditSongScreen extends StatefulWidget {
  final Song song;

  EditSongScreen({super.key, Song? song})
    : song =
          song ??
          Song(
            id: null,
            songName: '',
            author: '',
            totalListens: 0,
            isActive: true,
            createdAt: DateTime.now(),
            singerIds: [],
            categoryIds: [],
          );

  @override
  State<EditSongScreen> createState() => _EditSongScreenState();
}

class _EditSongScreenState extends State<EditSongScreen> {
  final _formKey = GlobalKey<FormState>();
  late Song _editedSong;

  @override
  void initState() {
    super.initState();
    _editedSong = widget.song;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final songsManager = Provider.of<SongsManager>(context, listen: false);

    if (_editedSong.id == null) {
      await songsManager.addSong(_editedSong);
    } else {
      await songsManager.updateSong(_editedSong);
    }

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editedSong.id == null ? 'Add Song' : 'Edit Song'),
        actions: [IconButton(icon: const Icon(Icons.save), onPressed: _save)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(
                label: 'Song Name',
                initial: _editedSong.songName,
                onSaved: (v) => _editedSong = _editedSong.copyWith(songName: v),
              ),
              _buildTextField(
                label: 'Author',
                initial: _editedSong.author,
                onSaved: (v) => _editedSong = _editedSong.copyWith(author: v),
              ),
              const SizedBox(height: 16),
              _buildImagePicker(),
              const SizedBox(height: 16),
              _buildSongPicker(),
              const SizedBox(height: 16),
              _buildLrcPicker(),
              const SizedBox(height: 16),
              _buildLyricPicker(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String initial,
    required Function(String) onSaved,
  }) {
    return TextFormField(
      initialValue: initial,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          value == null || value.isEmpty ? 'Required field' : null,
      onSaved: (value) => onSaved(value!),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Song Image"),
        const SizedBox(height: 8),
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _editedSong.songImage != null
                ? Image.file(_editedSong.songImage!, fit: BoxFit.cover)
                : (_editedSong.songImgUrl.isNotEmpty
                      ? Image.network(_editedSong.songImgUrl, fit: BoxFit.cover)
                      : Image.asset(
                          'assets/other_images/no-img.png',
                          fit: BoxFit.cover,
                        )),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(Icons.upload_file),
          label: const Text("Choose Image"),
          onPressed: () async {
            final picker = ImagePicker();
            final result = await picker.pickImage(source: ImageSource.gallery);
            if (result == null) return;
            setState(() {
              _editedSong = _editedSong.copyWith(songImage: File(result.path));
            });
          },
        ),
      ],
    );
  }

  Widget _buildSongPicker() {
    return _filePicker(
      label: "Pick Song File",
      current: _editedSong.songFile,
      url: _editedSong.songFileUrl,
      onPicked: (file) {
        setState(() {
          _editedSong = _editedSong.copyWith(songFile: file);
        });
      },
    );
  }

  Widget _buildLrcPicker() {
    return _filePicker(
      label: "Pick LRC File",
      current: _editedSong.lrcFile,
      url: _editedSong.lrcFileUrl,
      onPicked: (file) {
        setState(() {
          _editedSong = _editedSong.copyWith(lrcFile: file);
        });
      },
    );
  }

  Widget _buildLyricPicker() {
    return _filePicker(
      label: "Pick Lyric File",
      current: _editedSong.lyricFile,
      url: _editedSong.lyricFileUrl,
      onPicked: (file) {
        setState(() {
          _editedSong = _editedSong.copyWith(lyricFile: file);
        });
      },
    );
  }

  Widget _filePicker({
    required String label,
    required File? current,
    required String url,
    required void Function(File) onPicked,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        Row(
          children: [
            current == null && url.isEmpty
                ? const Text("No file selected")
                : const Text("File selected ✔"),
            const Spacer(),
            TextButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text("Choose"),
              onPressed: () async {
                final picker = ImagePicker();
                final result = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                if (result == null) return;
                onPicked(File(result.path));
              },
            ),
          ],
        ),
      ],
    );
  }
}
