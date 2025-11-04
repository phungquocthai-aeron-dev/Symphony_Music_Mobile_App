import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';
import '../models/singer.dart';
import '../utils/pocketbase_client.dart';

class SingersService {
  String _getFileUrl(PocketBase pb, RecordModel record, String fieldName) {
    final fileName = record.getStringValue(fieldName);
    if (fileName.isEmpty) return '';
    return pb.files.getUrl(record, fileName).toString();
  }

  Future<Singer?> addSinger(Singer singer) async {
    try {
      final pb = await getPocketbaseInstance();
      final userId = pb.authStore.record!.id;
      final files = <http.MultipartFile>[];

      if (singer.avatarFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'avatar',
            await singer.avatarFile!.readAsBytes(),
            filename: singer.avatarFile!.uri.pathSegments.last,
          ),
        );
      }

      final singerModel = await pb
          .collection('singers')
          .create(body: {...singer.toJson(), 'userId': userId}, files: files);

      return singer.copyWith(
        id: singerModel.id,
        avatarUrl: _getFileUrl(pb, singerModel, 'avatar'),
      );
    } catch (e) {
      print('Error adding singer: $e');
      return null;
    }
  }

  Future<List<Singer>> fetchSingers({bool filteredByUser = false}) async {
    final List<Singer> singers = [];
    try {
      final pb = await getPocketbaseInstance();
      final userId = pb.authStore.record?.id;

      final singerModels = await pb
          .collection('singers')
          .getFullList(
            filter: filteredByUser && userId != null
                ? "userId='$userId'"
                : null,
          );

      for (final record in singerModels) {
        singers.add(
          Singer.fromJson(
            record.toJson()
              ..addAll({'avatar': _getFileUrl(pb, record, 'avatar')}),
          ),
        );
      }
      return singers;
    } catch (e) {
      print('Error fetching singers: $e');
      return singers;
    }
  }

  Future<Singer?> updateSinger(Singer singer) async {
    try {
      final pb = await getPocketbaseInstance();
      final files = <http.MultipartFile>[];

      if (singer.avatarFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'avatar',
            await singer.avatarFile!.readAsBytes(),
            filename: singer.avatarFile!.uri.pathSegments.last,
          ),
        );
      }

      final singerModel = await pb
          .collection('singers')
          .update(singer.id!, body: singer.toJson(), files: files);

      return singer.copyWith(
        avatarUrl: singer.avatarFile != null
            ? _getFileUrl(pb, singerModel, 'avatar')
            : singer.avatarUrl,
      );
    } catch (e) {
      print('Error updating singer: $e');
      return null;
    }
  }

  Future<bool> deleteSinger(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      await pb.collection('singers').delete(id);
      return true;
    } catch (e) {
      print('Error deleting singer: $e');
      return false;
    }
  }
}
