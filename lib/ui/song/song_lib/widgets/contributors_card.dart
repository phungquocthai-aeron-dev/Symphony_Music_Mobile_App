import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/follows_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:symphony_music_app/models/song.dart';

class ContributorsCard extends StatelessWidget {
  final Song song;

  const ContributorsCard({Key? key, required this.song}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final followManager = context.watch<FollowManager>();
    final singerManager = context.watch<SingersManager>();

    final singers = singerManager.findByIds(song.singerIds);

    return Card(
      color: Colors.grey.shade900,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (singers.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Các nghệ sĩ tham gia",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...singers.map((singer) {
                    final singerIdStr = singer.id.toString();
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  singer.stageName,
                                  style: const TextStyle(
                                    fontSize: 16, // tăng cỡ chữ
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () =>
                                    followManager.toggleFollow(singerIdStr),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.white54),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                child: Text(
                                  followManager.isFollowing(singerIdStr)
                                      ? "Đang theo dõi"
                                      : "Theo dõi",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "Nghệ sĩ / Giọng ca chính",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 12),
                ],
              ),

            // Nhà sản xuất
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Nhà sản xuất",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  song.author,
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
