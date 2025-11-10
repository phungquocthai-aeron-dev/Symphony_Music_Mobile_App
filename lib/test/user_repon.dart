import 'package:symphony_music_app/models/user.dart';

class UserRepon {
  Future<User?> fetchUser() async {
    await Future.delayed(const Duration(seconds: 1));
    return null;
  }
}
