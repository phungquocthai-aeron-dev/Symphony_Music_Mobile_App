import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/albums_manager.dart';
import '../../models/album.dart';
import '../../models/song.dart';
import '../../managers/songs_manager.dart';
import '../../managers/singers_manager.dart';

class EditAlbumScreen extends StatefulWidget {
  final Album album;

  EditAlbumScreen({super.key, Album? album})
    : album =
          album ??
          Album(
            id: null,
            albumName: '',
            description: '',
            releaseDate: DateTime.now(),
            isActive: true,
            albumImage: null,
            albumImgUrl: '',
            singerId: '',
            songIds: [],
          );

  @override
  State<EditAlbumScreen> createState() => _EditAlbumScreenState();
}

class _EditAlbumScreenState extends State<EditAlbumScreen> {
  final _formKey = GlobalKey<FormState>();
  late Album _editedAlbum;
  bool _loadingSongs = true;
  List<Song> _ownerSongs = [];

  @override
  void initState() {
    super.initState();
    _editedAlbum = widget.album;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final songsManager = context.read<SongsManager>();
      final singersManager = context.read<SingersManager>();

      singersManager.fetchSingers();

      await songsManager.fetchSongs(filteredByUser: false);
      _ownerSongs = await songsManager.findSongsByOwnerSinger();

      setState(() => _loadingSongs = false);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_editedAlbum.id == null) {
      await context.read<AlbumsManager>().addAlbum(_editedAlbum);
    } else {
      await context.read<AlbumsManager>().updateAlbum(_editedAlbum);
    }

    if (mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final singers = context.watch<SingersManager>().singers;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editedAlbum.id == null ? 'Tạo Album' : 'Cập nhật Album'),
        actions: [IconButton(icon: const Icon(Icons.save), onPressed: _save)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(
                label: 'Tên Album',
                initial: _editedAlbum.albumName,
                onSaved: (v) =>
                    _editedAlbum = _editedAlbum.copyWith(albumName: v),
              ),
              _buildTextField(
                label: 'Mô tả',
                initial: _editedAlbum.description,
                onSaved: (v) =>
                    _editedAlbum = _editedAlbum.copyWith(description: v),
              ),
              _buildDatePicker(),
              const SizedBox(height: 16),
              _buildImagePicker(),
              const SizedBox(height: 16),
              _buildSingerSelector(singers),
              const SizedBox(height: 16),
              _loadingSongs
                  ? const Center(child: CircularProgressIndicator())
                  : _buildSongsSelector(),
              const SizedBox(height: 100),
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
          value == null || value.isEmpty ? 'Yêu cầu phải có tập tin' : null,
      onSaved: (value) => onSaved(value!),
    );
  }

  Widget _buildDatePicker() {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text("Ngày phát hành"),
      subtitle: Text("${_editedAlbum.releaseDate.toLocal()}".split(' ')[0]),
      trailing: const Icon(Icons.calendar_today),
      onTap: () async {
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _editedAlbum.releaseDate,
          firstDate: DateTime(1950),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          setState(() {
            _editedAlbum = _editedAlbum.copyWith(releaseDate: picked);
          });
        }
      },
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Bìa Album"),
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
            child: _editedAlbum.albumImage != null
                ? Image.file(_editedAlbum.albumImage!, fit: BoxFit.cover)
                : (_editedAlbum.albumImgUrl.isNotEmpty
                      ? Image.network(
                          _editedAlbum.albumImgUrl,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          'assets/other_images/no-img.png',
                          fit: BoxFit.cover,
                        )),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(Icons.upload_file),
          label: const Text("Chọn ảnh bìa"),
          onPressed: () async {
            final picker = ImagePicker();
            final result = await picker.pickImage(source: ImageSource.gallery);
            if (result == null) return;
            setState(() {
              _editedAlbum = _editedAlbum.copyWith(
                albumImage: File(result.path),
              );
            });
          },
        ),
      ],
    );
  }

  Widget _buildSingerSelector(List singers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Chọn ca sĩ"),
        Wrap(
          spacing: 8,
          children: singers.map<Widget>((singer) {
            final isSelected = _editedAlbum.singerId == singer.id;
            return ChoiceChip(
              label: Text(singer.stageName),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _editedAlbum = _editedAlbum.copyWith(singerId: singer.id!);
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSongsSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Chọn bài hát trong album"),
        Wrap(
          spacing: 8,
          children: _ownerSongs.map((song) {
            final isSelected = _editedAlbum.songIds.contains(song.id);

            return FilterChip(
              label: Text(song.songName),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _editedAlbum.songIds.add(song.id!);
                  } else {
                    _editedAlbum.songIds.remove(song.id!);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
