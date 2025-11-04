import 'package:flutter/foundation.dart';
import '../services/follows_service.dart';

class FollowManager with ChangeNotifier {
  final FollowService _service = FollowService();
  final Map<String, Set<String>> _userFollows = {};

  Future<void> follow(String userId, String singerId) async {
    final success = await _service.followSinger(userId, singerId);
    if (success) {
      _userFollows.putIfAbsent(userId, () => {}).add(singerId);
      notifyListeners();
    }
  }

  Future<void> unfollow(String userId, String singerId) async {
    final success = await _service.unfollowSinger(userId, singerId);
    if (success) {
      _userFollows[userId]?.remove(singerId);
      notifyListeners();
    }
  }

  Future<void> fetchFollowedSingers(String userId) async {
    final followed = await _service.getFollowedSingerIds(userId);
    _userFollows[userId] = followed.toSet();
    notifyListeners();
  }

  bool isFollowing(String userId, String singerId) {
    return _userFollows[userId]?.contains(singerId) ?? false;
  }

  List<String> getFollowedSingers(String userId) {
    return _userFollows[userId]?.toList() ?? [];
  }
}
