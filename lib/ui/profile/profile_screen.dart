import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/managers/playlists_manager.dart';
import 'package:symphony_music_app/models/playlist.dart';
import 'package:symphony_music_app/providers/playlist_song_provider.dart';
import 'package:symphony_music_app/ui/profile/profile_setting.dart';
import 'package:symphony_music_app/models/user.dart';
import 'package:symphony_music_app/services/users_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _currentUser;
  bool _loading = true;
  late AuthManager _authManager;
  late PlaylistsProvider playlistsProvider;

  @override
  void initState() {
    super.initState();
    _authManager = context.read<AuthManager>();
    playlistsProvider = context.read<PlaylistsProvider>();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      _currentUser = await _authManager.user;
      if (_currentUser != null) {
        // Truyền userId hiện tại
        await playlistsProvider.fetchPlaylists(_currentUser!.id);
        setState(() {
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      print('Error fetching user: $e');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Không có dữ liệu người dùng',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final username = _currentUser!.fullname;
    final avatarUrl = _currentUser!.avatarUrl;
    final provider = context.watch<PlaylistsProvider>();
    List<Playlist> playlists = provider.items;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFe26da3), Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey[800],
                        backgroundImage:
                            (avatarUrl != null && avatarUrl.isNotEmpty)
                            ? NetworkImage(avatarUrl)
                            : null,
                        child: (avatarUrl == null || avatarUrl.isEmpty)
                            ? const Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.white70,
                              )
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      OutlinedButton(
                        onPressed: () async {
                          if (_currentUser == null) return;

                          final updatedUser = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ProfileSetting(user: _currentUser!),
                            ),
                          );

                          if (updatedUser != null && mounted) {
                            setState(() => _currentUser = updatedUser);
                          }
                        },
                        child: const Text('Chỉnh sửa'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  'Danh sách phát',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    playlists.isEmpty
                        ? const Center(
                            child: Text(
                              "Bạn chưa có playlist nào.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: playlists.length,
                            itemBuilder: (context, index) {
                              final playlist = playlists[index];
                              return Card(
                                color: Colors.grey[850],
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 16,
                                  ),
                                  leading: const Icon(
                                    Icons.queue_music,
                                    color: Colors.greenAccent,
                                  ),
                                  title: Text(
                                    playlist.playlistName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "${playlist.songIds.length} bài hát",
                                    style: const TextStyle(
                                      color: Colors.white54,
                                    ),
                                  ),
                                  onTap: () => context.goNamed(
                                    'playlist',
                                    extra: playlist,
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
