import 'package:flutter/foundation.dart';
import '../models/singer.dart';
import '../services/singers_service.dart';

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
      return _singers.firstWhere((s) => s.userId == userId);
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
}
