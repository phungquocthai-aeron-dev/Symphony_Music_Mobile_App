import 'package:flutter/foundation.dart';
import '../../models/user.dart';
import '../services/users_service.dart';

class UsersManager with ChangeNotifier {
  final UsersService _usersService = UsersService();
  List<User> _users = [];

  List<User> get users => [..._users];
  int get userCount => _users.length;

  Future<void> fetchUsers() async {
    _users = await _usersService.fetchUsers();
    notifyListeners();
  }

  Future<void> addUser(User user) async {
    final newUser = await _usersService.addUser(user);
    if (newUser != null) {
      _users.add(newUser);
      notifyListeners();
    }
  }

  Future<User?> updateUser(User user) async {
    final index = _users.indexWhere((u) => u.id == user.id);
    User? updatedUser = user;
    if (index >= 0) {
      updatedUser = await _usersService.updateUser(user);
      if (updatedUser != null) {
        _users[index] = updatedUser;
        notifyListeners();
      }
    }
    return updatedUser;
  }

  Future<void> deleteUser(String id) async {
    final index = _users.indexWhere((u) => u.id == id);
    if (index >= 0 && await _usersService.deleteUser(id)) {
      _users.removeAt(index);
      notifyListeners();
    }
  }

  User? findById(int id) {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  User? findByEmail(String email) {
    try {
      return _users.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  User? findByPhone(String phone) {
    try {
      return _users.firstWhere((u) => u.phone == phone);
    } catch (e) {
      return null;
    }
  }

  List<User> findByRole(String role) {
    return _users
        .where((u) => u.role.toLowerCase() == role.toLowerCase())
        .toList();
  }

  List<User> getActiveUsers() {
    return _users.where((u) => u.isActive).toList();
  }
}
