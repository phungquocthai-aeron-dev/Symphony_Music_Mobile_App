import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/models/user.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';

class AppDrawer extends StatelessWidget {
  final User? currentUser;
  const AppDrawer({super.key, required this.currentUser});
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: <Widget>[
          AppBar(
            title: const Text("Groovy!"),
            automaticallyImplyLeading: false,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.shop),
            title: const Text("Trang chủ"),
            onTap: () {
              context.go('/home');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_search),
            title: const Text("Thông tin cá nhân"),
            onTap: () {
              context.push('/profile');
            },
          ),
          const Divider(),

          // Chi SINGER moi co quyen vao
          if (currentUser?.role == 'SINGER') ...[
            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text('Quản lý bài hát'),
              onTap: () {
                context.push('/my-songs');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Quản lý album'),
              onTap: () {
                context.push('/my-albums');
              },
            ),
            const Divider(),
          ],

          ListTile(
            leading: const Icon(Icons.color_lens),
            title: const Text("Chọn màu chủ đạo"),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) {
                  final themeProvider = context.read<ThemeProvider>();
                  return AlertDialog(
                    title: const Text("Chọn màu primary"),
                    content: Wrap(
                      spacing: 8,
                      children: themeProvider.availableColors.map((color) {
                        return GestureDetector(
                          onTap: () {
                            themeProvider.setPrimaryColor(color);
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: const Text("Chế độ sáng/tối"),
            onTap: () {
              context.read<ThemeProvider>().toggleDarkMode();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.exit_to_app),
            title: const Text('Logout'),
            onTap: () {
              context.read<AuthManager>().logout();
            },
          ),
        ],
      ),
    );
  }
}
