import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/models/song.dart';
import 'package:symphony_music_app/managers/follows_manager.dart';
import 'package:symphony_music_app/managers/singers_manager.dart';
import 'package:go_router/go_router.dart';

class ArtistIntroCard extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;

  const ArtistIntroCard({Key? key, required this.song, required this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final followManager = context.watch<FollowManager>();
    final singerManager = context.watch<SingersManager>();

    final singers = singerManager.findByIds(song.singerIds);
    final mainSinger = singers.isNotEmpty ? singers.first : null;

    return InkWell(
      onTap: () => context.push('/singer/${mainSinger?.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Card(
        color: Colors.grey.shade900,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh ca sĩ
            Stack(
              children: [
                ClipRRect(
                  child: mainSinger != null && mainSinger.avatarUrl.isNotEmpty
                      ? Image.network(
                          mainSinger.avatarUrl,
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => const Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          height: 180,
                          color: Colors.grey.shade300,
                          child: const Icon(
                            Icons.person,
                            size: 60,
                            color: Colors.grey,
                          ),
                        ),
                ),
                const Positioned(
                  left: 12,
                  top: 12,
                  child: Text(
                    "Giới thiệu về nghệ sĩ",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          offset: Offset(1, 1),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mainSinger != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            mainSinger.stageName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => followManager.toggleFollow(
                            mainSinger.id.toString(),
                          ),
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
                            followManager.isFollowing(mainSinger.id.toString())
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
                    const SizedBox(height: 6),
                    Text(
                      "${song.totalListens} người nghe hằng tháng",
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text.rich(
                      TextSpan(
                        text: "${mainSinger.stageName}, là....... ",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        children: const [
                          TextSpan(
                            text: " xem thêm",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const Text(
                      "Không có thông tin nghệ sĩ",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
