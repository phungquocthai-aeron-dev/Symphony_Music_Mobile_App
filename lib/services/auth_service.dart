import 'package:pocketbase/pocketbase.dart';
import '../models/user.dart';
import '../utils/pocketbase_client.dart';

class AuthService {
  void Function(User? user)? onAuthChange;

  AuthService({this.onAuthChange}) {
    if (onAuthChange != null) {
      getPocketbaseInstance().then((pb) {
        pb.authStore.onChange.listen((event) {
          onAuthChange!(
            event.record == null ? null : User.fromJson(event.record!.toJson()),
          );
        });
      });
    }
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
  }) async {
    final pb = await getPocketbaseInstance();

    try {
      final record = await pb
          .collection('users')
          .create(
            body: {
              'email': email,
              'password': password,
              'passwordConfirm': password,
              'fullname': fullname,
              'phone': phone,
              'gender': gender,
              'dob': (dob ?? DateTime(2000, 1, 1)).toIso8601String(),
              'role': role,
              'is_active': true,
              'avatar': avatar,
            },
          );

      return User.fromJson(record.toJson());
    } catch (error) {
      if (error is ClientException) {
        throw Exception(error.response['message']);
      }
      throw Exception('Đã xảy ra lỗi khi đăng ký');
    }
  }

  Future<User> login(String email, String password) async {
    final pb = await getPocketbaseInstance();

    try {
      final authRecord = await pb
          .collection('users')
          .authWithPassword(email, password);
      return User.fromJson(authRecord.record.toJson());
    } catch (error) {
      if (error is ClientException) {
        throw Exception(error.response['message']);
      }
      throw Exception('Đã xảy ra lỗi khi đăng nhập');
    }
  }

  Future<void> logout() async {
    final pb = await getPocketbaseInstance();
    pb.authStore.clear();
  }

  Future<User?> getUserFromStore() async {
    final pb = await getPocketbaseInstance();
    final model = pb.authStore.record;

    if (model == null) return null;

    return User.fromJson(model.toJson());
  }

  //tạm dùng
  Future<User?> get currentUser async {
    return await getUserFromStore();
  }

  //test yêu thích
  Future<User?> getFirstUser() async {
    try {
      final pb = await getPocketbaseInstance();
      final records = await pb.collection('users').getList(perPage: 1);

      if (records.items.isNotEmpty) {
        return User.fromJson(records.items.first.toJson());
      }
      return null;
    } catch (e) {
      print('Error fetching first user: $e');
      return null;
    }
  }
}
