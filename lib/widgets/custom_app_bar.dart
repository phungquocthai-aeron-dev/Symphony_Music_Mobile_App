import 'package:flutter/material.dart';
import 'package:symphony_music_app/core/constants.dart';
import 'package:symphony_music_app/features/profile/profile_screen.dart';

class CustomAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor, AppColors.blackColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Avatar người dùng có thể nhấn
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 17,
                  backgroundImage: const AssetImage(
                    'assets/user_avatars/user_avatar.jpg',
                  ),
                  backgroundColor: Colors.grey[300],
                ),
              ),

              const SizedBox(width: 12),

              // Tên app
              const Text(
                'Symphony',
                style: TextStyle(
                  color: Colors.white,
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
