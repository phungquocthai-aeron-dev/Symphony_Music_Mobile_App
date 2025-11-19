import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/models/user.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  final User? currentUser;

  const CustomAppBar({
    super.key,
    required this.title,
    required this.currentUser,
  });

  @override
  Size get preferredSize => const Size.fromHeight(100);

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Container(
      height: preferredSize.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.primaryColor, theme.blackColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Builder(
                builder: (context) => GestureDetector(
                  onTap: () => Scaffold.of(context).openDrawer(),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundImage: NetworkImage(currentUser!.avatarUrl),
                    backgroundColor: Colors.grey[300],
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                title,
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
