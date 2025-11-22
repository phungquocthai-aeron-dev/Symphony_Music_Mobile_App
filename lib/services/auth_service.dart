import 'dart:convert';

import 'package:pocketbase/pocketbase.dart';
import '../models/user.dart';
import '../utils/pocketbase_client.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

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

  String _getFileUrl(PocketBase pb, RecordModel record, String fieldName) {
    final fileName = record.getStringValue(fieldName);
    if (fileName.isEmpty) return '';
    return pb.files.getUrl(record, fileName).toString();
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

    // Kiểm tra email trùng
    try {
      final result = await pb
          .collection('users')
          .getList(filter: "email = '${email.trim()}'");
      if (result.items.isNotEmpty) {
        throw Exception('Email đã được sử dụng');
      }
    } catch (e) {
      print(e);
      if (e is! Exception || !e.toString().contains('Email đã được sử dụng')) {
        print(e);
        throw Exception('Lỗi kiểm tra email');
      }
      rethrow;
    }

    try {
      // Đọc ảnh mặc định từ assets
      final byteData = await rootBundle.load('assets/user_avatars/default.jpg');
      final buffer = byteData.buffer;

      // Tạo file tạm
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/default_avatar.jpg');
      await tempFile.writeAsBytes(buffer.asUint8List());

      // Tạo MultipartFile
      final avatarFile = await http.MultipartFile.fromPath(
        'avatar',
        tempFile.path,
        filename: 'default.jpg',
      );

      final record = await pb
          .collection('users')
          .create(
            body: {
              'email': email.trim(),
              'password': password,
              'passwordConfirm': password,
              'fullname': fullname,
              'phone': phone,
              'gender': gender,
              'dob': (dob ?? DateTime(2000, 1, 1)).toIso8601String(),
              'role': role,
              'is_active': true,
              'created_at': DateTime.now().toIso8601String(),
              'emailVisibility': true,
            },
            files: [avatarFile],
          );

      return User.fromJson(
        record.toJson()..['avatar'] = _getFileUrl(pb, record, 'avatar'),
      );
    } catch (error) {
      if (error is ClientException) {
        print(error);
        throw Exception(error.response['message']);
      }
      print(error);
      throw Exception('Đã xảy ra lỗi khi đăng ký');
    }
  }

  Future<User> login(String email, String password) async {
    final pb = await getPocketbaseInstance();

    try {
      final authRecord = await pb
          .collection('users')
          .authWithPassword(email, password);
      final Map<String, dynamic> rawJson = authRecord.record!.toJson();

      final user = User.fromJson(authRecord.record.toJson());

      return user.copyWith(
        avatarUrl: _getFileUrl(pb, authRecord.record, 'avatar'),
      );
    } catch (error) {
      if (error is ClientException) {
        throw Exception('Email hoặc mật khẩu không đúng');
        // throw Exception(error.response['message']);
      }
      throw Exception('Email hoặc mật khẩu không đúng');
    }
  }

  Future<void> logout() async {
    final pb = await getPocketbaseInstance();
    pb.authStore.clear();
  }

  Future<User?> getUserFromStore() async {
    final pb = await getPocketbaseInstance();

    if (pb.authStore.isValid && pb.authStore.model != null) {
      final user = User.fromJson(pb.authStore.model!.toJson());
      return user.copyWith(
        avatarUrl: _getFileUrl(pb, pb.authStore.model!, 'avatar'),
      );
    }
    return null;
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
