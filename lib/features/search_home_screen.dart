import 'package:flutter/material.dart';
import 'package:symphony_music_app/core/constants.dart';

class SearchHomeScreen extends StatelessWidget {
  const SearchHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(), // hiệu ứng cuộn tự nhiên
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/search_screen');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkGreyColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.search, color: AppColors.greyColor),
                      SizedBox(width: 8),
                      Text(
                        'Bạn muốn nghe gì?',
                        style: TextStyle(
                          color: AppColors.greyColor,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // -------------------- Khám phá --------------------
              const Text(
                "Khám phá nội dung mới mẻ",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildTag("#hip hop việt nam", () {}),
                    const SizedBox(width: 12),
                    _buildTag("#vietnamese trap", () {}),
                    const SizedBox(width: 12),
                    _buildTag("#pop rap", () {}),
                    const SizedBox(width: 12),
                    _buildTag("#indie vibe", () {}),
                    const SizedBox(width: 12),
                    _buildTag("#ballad chill", () {}),
                  ],
                ),
              ),
              //------------------------------------------------------------
              const SizedBox(height: 32),

              // -------------------- Duyệt tìm tất cả --------------------
              const Text(
                "Duyệt tìm tất cả",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildBox("Nhạc", Colors.pink, () {}),
                  _buildBox("Podcasts", Colors.teal, () {}),
                  _buildBox("Sự kiện trực tiếp", Colors.deepPurple, () {}),
                  _buildBox("Dành cho bạn", Colors.purpleAccent, () {}),
                  _buildBox("Bản phát hành mới", Colors.green, () {}),
                  _buildBox("Mới phát hành", Colors.orange, () {}),
                  _buildBox("Top Việt Nam", Colors.indigo, () {}),
                  _buildBox("Chill buổi tối", Colors.blueGrey, () {}),
                ],
              ),
              // ------------------------------------------------------------
              const SizedBox(height: 32),

              //-------------------- Gợi ý --------------------
              const Text(
                "Gợi ý cho bạn",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildBox("Top Hits 2025", Colors.redAccent, () {}),
              const SizedBox(height: 52),
              //------------------------------------------------------------
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.music_note,
              color: AppColors.textDarkThemeColor,
              size: 40,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textDarkThemeColor),
          ),
        ],
      ),
    );
  }

  Widget _buildBox(String text, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        height: 80,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textDarkThemeColor,
          ),
        ),
      ),
    );
  }
}
