import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';
import '../models/user.dart';
import '../utils/pocketbase_client.dart';

class UsersService {
  String _getFileUrl(PocketBase pb, RecordModel record, String fieldName) {
    final fileName = record.getStringValue(fieldName);
    if (fileName.isEmpty) return '';
    return pb.files.getUrl(record, fileName).toString();
  }

  Future<List<User>> fetchUsers() async {
    try {
      final pb = await getPocketbaseInstance();
      final records = await pb
          .collection('users')
          .getList(); // lấy tất cả records
      return records.items.map((record) {
        return User.fromJson(
          record.toJson()
            ..addAll({'avatar': _getFileUrl(pb, record, 'avatar')}),
        );
      }).toList();
    } catch (error) {
      print('Error fetching users: $error');
      return [];
    }
  }

  Future<User?> getUserById(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      final record = await pb.collection('users').getOne(id);
      return User.fromJson(
        record.toJson()..addAll({'avatar': _getFileUrl(pb, record, 'avatar')}),
      );
    } catch (error) {
      print('Error fetching user by id: $error');
      return null;
    }
  }

  Future<User?> addUser(User user) async {
    try {
      final pb = await getPocketbaseInstance();
      final files = <http.MultipartFile>[];

      if (user.avatarFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'avatar',
            await user.avatarFile!.readAsBytes(),
            filename: user.avatarFile!.uri.pathSegments.last,
          ),
        );
      }

      final record = await pb
          .collection('users')
          .create(body: user.toJson(), files: files);

      return user.copyWith(
        id: record.id,
        avatarUrl: _getFileUrl(pb, record, 'avatar'),
      );
    } catch (error) {
      print('Error adding user: $error');
      return null;
    }
  }

  Future<User?> updateUser(User user) async {
    try {
      final pb = await getPocketbaseInstance();
      final files = <http.MultipartFile>[];

      if (user.avatarFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'avatar',
            await user.avatarFile!.readAsBytes(),
            filename: user.avatarFile!.uri.pathSegments.last,
          ),
        );
      }

      final record = await pb
          .collection('users')
          .update(user.id!, body: user.toJson(), files: files);

      return user.copyWith(
        avatarUrl: user.avatarFile != null
            ? _getFileUrl(pb, record, 'avatar')
            : user.avatarUrl,
      );
    } catch (error) {
      print('Error updating user: $error');
      return null;
    }
  }

  Future<bool> deleteUser(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      await pb.collection('users').delete(id);
      return true;
    } catch (error) {
      print('Error deleting user: $error');
      return false;
    }
  }
}
