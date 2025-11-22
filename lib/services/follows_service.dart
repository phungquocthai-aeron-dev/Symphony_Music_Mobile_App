import '../utils/pocketbase_client.dart';

class FollowService {
  Future<bool> followSinger(String userId, String singerId) async {
    try {
      final pb = await getPocketbaseInstance();

      // Kiểm tra đã follow chưa
      final existing = await pb
          .collection('follows')
          .getFullList(filter: 'user_id="$userId" && singer_id="$singerId"');

      if (existing.isNotEmpty) return false; // đã follow

      await pb
          .collection('follows')
          .create(
            body: {
              'user_id': userId,

              'singer_id': singerId,
              'followAt': DateTime.now().toIso8601String(),
            },
          );

      return true;
    } catch (e) {
      print('Error follow singer: $e');
      return false;
    }
  }

  Future<bool> unfollowSinger(String userId, String singerId) async {
    try {
      final pb = await getPocketbaseInstance();

      final existing = await pb
          .collection('follows')
          .getFullList(filter: 'user_id="$userId" && singer_id="$singerId"');

      if (existing.isEmpty) return false; // chưa follow

      await pb.collection('follows').delete(existing.first.id);
      return true;
    } catch (e) {
      print('Error unfollow singer: $e');
      return false;
    }
  }

  Future<List<String>> getFollowedSingerIds(String userId) async {
    try {
      final pb = await getPocketbaseInstance();
      final records = await pb
          .collection('follows')
          .getFullList(filter: 'user_id="$userId"');

      return records.map((r) => r.getStringValue('singer_id')).toList();
    } catch (e) {
      print('Error fetching followed singers: $e');
      return [];
    }
  }

  Future<bool> isFollowing(String userId, String singerId) async {
    final followed = await getFollowedSingerIds(userId);
    return followed.contains(singerId);
  }
}
