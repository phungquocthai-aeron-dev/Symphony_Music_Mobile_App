import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/categories_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import '../../models/song.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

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

  late TextEditingController _songNameController;
  late TextEditingController _authorController;

  @override
  void initState() {
    super.initState();
    _editedSong = widget.song;

    _songNameController = TextEditingController(text: _editedSong.songName);
    _authorController = TextEditingController(text: _editedSong.author);

    final singersManager = Provider.of<SingersManager>(context, listen: false);
    final categoriesManager = Provider.of<CategoriesManager>(
      context,
      listen: false,
    );
    singersManager.fetchSingers();
    categoriesManager.fetchCategories();
  }

  @override
  void dispose() {
    // ✅ Cleanup controllers để tránh memory leak
    _songNameController.dispose();
    _authorController.dispose();
    super.dispose();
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
    if (mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editedSong.id == null ? 'Thêm bài hát mới' : 'Cập nhật bài hát',
        ),
        actions: [IconButton(icon: const Icon(Icons.save), onPressed: _save)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextFieldWithController(
                label: 'Tên bài hát',
                controller: _songNameController,
                onSaved: (v) => _editedSong = _editedSong.copyWith(songName: v),
              ),
              _buildTextFieldWithController(
                label: 'Tác giả',
                controller: _authorController,
                onSaved: (v) => _editedSong = _editedSong.copyWith(author: v),
              ),
              const SizedBox(height: 16),
              _buildSingerSelector(),
              const SizedBox(height: 16),
              _buildCategorySelector(),
              const SizedBox(height: 16),
              _buildImagePicker(),
              const SizedBox(height: 16),
              _buildSongPicker(),
              const SizedBox(height: 16),
              _buildLrcPicker(),
              const SizedBox(height: 16),
              _buildLyricPicker(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFieldWithController({
    required String label,
    required TextEditingController controller,
    required Function(String) onSaved,
  }) {
    return TextFormField(
      controller: controller,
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
        const Text("Ảnh bìa"),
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
          label: const Text("Chọn ảnh"),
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
    if (_editedSong.id != null) return const SizedBox();
    return _filePicker(
      label: "Chọn tập tin bài hát (.mp3)",
      current: _editedSong.songFile,
      url: _editedSong.songFileUrl,
      onPicked: (file) {
        setState(() {
          _editedSong = _editedSong.copyWith(songFile: file);
        });
      },
      allowedExtensions: ['mp3'],
    );
  }

  Widget _buildLrcPicker() {
    return _filePicker(
      label: "Chọn file LRC (.lrc)",
      current: _editedSong.lrcFile,
      url: _editedSong.lrcFileUrl,
      onPicked: (file) {
        setState(() {
          _editedSong = _editedSong.copyWith(lrcFile: file);
        });
      },
      allowedExtensions: ['lrc'],
    );
  }

  Widget _buildLyricPicker() {
    return _filePicker(
      label: "Chọn tập tin lời bài hát (.txt)",
      current: _editedSong.lyricFile,
      url: _editedSong.lyricFileUrl,
      onPicked: (file) {
        setState(() {
          _editedSong = _editedSong.copyWith(lyricFile: file);
        });
      },
      allowedExtensions: ['txt'],
    );
  }

  Widget _filePicker({
    required String label,
    required File? current,
    required String url,
    required void Function(File) onPicked,
    required List<String> allowedExtensions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        Row(
          children: [
            current == null && url.isEmpty
                ? const Text("Chưa chọn tập tin nào")
                : const Text("Đã chọn tập tin"),
            const Spacer(),
            TextButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text("Chọn tập tin"),
              onPressed: () async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: allowedExtensions,
                );
                if (result == null || result.files.isEmpty) return;
                onPicked(File(result.files.first.path!));
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSingerSelector() {
    final singers = Provider.of<SingersManager>(context, listen: false).singers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Chọn ca sĩ"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: singers.map((singer) {
            final isSelected = _editedSong.singerIds.contains(singer.id);
            return FilterChip(
              label: Text(singer.stageName),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected && singer.id != null) {
                    _editedSong.singerIds.add(singer.id!);
                  } else {
                    _editedSong.singerIds.remove(singer.id);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    final categories = Provider.of<CategoriesManager>(
      context,
      listen: false,
    ).categories;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Chọn thể loại"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: categories.map((cat) {
            final isSelected = _editedSong.categoryIds.contains(cat.id);
            return FilterChip(
              label: Text(cat.categoryName),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (cat.id != null) {
                    if (selected) {
                      _editedSong.categoryIds.add(cat.id!);
                    } else {
                      _editedSong.categoryIds.remove(cat.id!);
                    }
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
