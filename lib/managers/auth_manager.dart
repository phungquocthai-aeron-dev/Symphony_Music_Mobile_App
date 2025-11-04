import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../models/user.dart';
import '../../services/auth_service.dart';

class AuthManager with ChangeNotifier {
  late final AuthService _authService;
  User? _loggedInUser;

  AuthManager() {
    _authService = AuthService(
      onAuthChange: (User? user) {
        _loggedInUser = user;
        notifyListeners();
      },
    );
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

  Future<User> login(String email, String password) {
    return _authService.login(email, password);
  }

  Future<void> tryAutoLogin() async {
    final user = await _authService.getUserFromStore();
    if (_loggedInUser != null) {
      _loggedInUser = user;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    return _authService.logout();
  }
}
