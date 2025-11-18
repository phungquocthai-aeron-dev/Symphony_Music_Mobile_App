import 'package:flutter/foundation.dart';
import 'package:symphony_music_app/utils/pocketbase_client.dart';
import '../services/follows_service.dart';

class FollowManager with ChangeNotifier {
  final FollowService _service = FollowService();
  Set<String> _followedSingerIds = {};

  Future<void> follow(String singerId) async {
    final pb = await getPocketbaseInstance();
    final userId = pb.authStore.record!.id;

    final success = await _service.followSinger(userId, singerId);
    if (success) {
      _followedSingerIds.add(singerId);
      notifyListeners();
    }
  }

  Future<void> unfollow(String singerId) async {
    final pb = await getPocketbaseInstance();
    final userId = pb.authStore.record!.id;

    final success = await _service.unfollowSinger(userId, singerId);
    if (success) {
      _followedSingerIds.remove(singerId);
      notifyListeners();
    }
  }

  Future<void> fetchFollowedSingers() async {
    final pb = await getPocketbaseInstance();
    final userId = pb.authStore.record!.id;

    final followed = await _service.getFollowedSingerIds(userId);
    _followedSingerIds = followed.toSet();

    notifyListeners();
  }

  bool isFollowing(String singerId) {
    return _followedSingerIds.contains(singerId);
  }

  List<String> get followedSingers => _followedSingerIds.toList();

  Future<void> toggleFollow(String singerId) async {
    if (isFollowing(singerId)) {
      await unfollow(singerId);
    } else {
      await follow(singerId);
    }
  }
}
