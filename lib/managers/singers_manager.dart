import 'package:flutter/foundation.dart';
import 'package:symphony_music_app/managers/songs_manager.dart';
import '../models/singer.dart';
import '../services/singers_service.dart';
import 'package:collection/collection.dart';

class SingersManager with ChangeNotifier {
  final SingersService _singersService = SingersService();
  List<Singer> _singers = [];

  List<Singer> get singers => [..._singers];

  Singer? findById(String id) {
    try {
      return _singers.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  Singer? findByUserId(String userId) {
    try {
      return _singers.firstWhere((s) => s.id == userId);
    } catch (e) {
      return null;
    }
  }

  List<Singer> findByIds(List<String> ids) {
    return _singers.where((s) => ids.contains(s.id)).toList();
  }

  /// Lấy toàn bộ ca sĩ
  Future<void> fetchSingers() async {
    _singers = await _singersService.fetchSingers();
    notifyListeners();
  }

  /// Lấy ca sĩ theo user hiện tại
  Future<void> fetchUserSingers() async {
    _singers = await _singersService.fetchSingers(filteredByUser: true);
    notifyListeners();
  }

  /// Thêm ca sĩ mới
  Future<void> addSinger(Singer singer) async {
    final newSinger = await _singersService.addSinger(singer);
    if (newSinger != null) {
      _singers.add(newSinger);
      notifyListeners();
    }
  }

  /// Cập nhật ca sĩ
  Future<void> updateSinger(Singer singer) async {
    final index = _singers.indexWhere((s) => s.id == singer.id);
    if (index >= 0) {
      final updated = await _singersService.updateSinger(singer);
      if (updated != null) {
        _singers[index] = updated;
        notifyListeners();
      }
    }
  }

  /// Xóa ca sĩ
  Future<void> deleteSinger(String id) async {
    final index = _singers.indexWhere((s) => s.id == id);
    if (index >= 0) {
      final success = await _singersService.deleteSinger(id);
      if (success) {
        _singers.removeAt(index);
        notifyListeners();
      }
    }
  }

  // Lấy ca sĩ theo tên
  List<Singer> filterSingersByName(String keyword) {
    if (keyword.isEmpty) return _singers;
    final lower = keyword.toLowerCase().trim();
    return _singers
        .where((s) => s.stageName.toLowerCase().contains(lower))
        .toList();
  }

  // Lấy danh sách ca sĩ nổi bật: Có số tổng lượt nghe của các bài hát cao nhất
  List<Singer> getTopSingersByListens({
    required SongsManager songsManager,
    int? quantity,
  }) {
    final Map<String, int> singerListenCount = {};

    // Duyệt bài hát active
    for (final song in songsManager.songs.where((s) => s.isActive)) {
      for (final singerId in song.singerIds) {
        singerListenCount[singerId] =
            (singerListenCount[singerId] ?? 0) + song.totalListens;
      }
    }

    if (singerListenCount.isEmpty) {
      return [];
    }

    final sorted = singerListenCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final limit = quantity ?? sorted.length;
    final topSingerIds = sorted.take(limit).map((e) => e.key).toList();

    final List<Singer> result = [];
    for (final singerId in topSingerIds) {
      final singer = findByUserId(singerId);
      if (singer != null) {
        result.add(singer);
      }
    }

    return result;
  }
}
