import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:symphony_music_app/services/users_service.dart';

import '../../models/user.dart';
import '../../services/auth_service.dart';

class AuthManager with ChangeNotifier {
  late final AuthService _authService;
  User? _loggedInUser = null;

  AuthManager() {
    _authService = AuthService(
      onAuthChange: (User? user) {
        _loggedInUser = user;
        notifyListeners();
      },
    );
    tryAutoLogin();
  }

  bool get isAuth {
    return _loggedInUser != null;
  }

  User? get user {
    return _loggedInUser;
  }

  Future<User> signup({
    required String email,
    required String password,
    required String fullname,
    String phone = '',
    String gender = 'Không xác định',
    DateTime? dob,
    String role = 'USER',
    String avatar = 'assets/user_avatars/default.jpg',
  }) {
    return _authService.signup(
      email: email,
      password: password,
      fullname: fullname,
      phone: phone,
      gender: gender,
      dob: dob,
      role: role,
      avatar: avatar,
    );
  }

  Future<User> login(String email, String password) async {
    final user = await _authService.login(email, password);
    _loggedInUser = user;
    notifyListeners();
    return user;
  }

  Future<void> tryAutoLogin() async {
    final user = await _authService.getUserFromStore();
    if (user != null) {
      _loggedInUser = user;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _loggedInUser = null;
    notifyListeners();
  }

  Future<User?> updateCurrentUser(User updatedUser) async {
    final userService = UsersService();
    try {
      final result = await userService.updateUser(updatedUser);
      if (result != null) {
        _loggedInUser = result;
        notifyListeners();
      }
      return result;
    } catch (e) {
      print('Update user error: $e');
      return null;
    }
  }
}
