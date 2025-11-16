import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';
import '../models/album.dart';
import '../utils/pocketbase_client.dart';

class AlbumsService {
  String _getFileUrl(PocketBase pb, RecordModel record, String fieldName) {
    final fileName = record.getStringValue(fieldName);
    if (fileName.isEmpty) return '';
    return pb.files.getUrl(record, fileName).toString();
  }

  Future<List<Album>> fetchAlbums({bool filteredByUser = false}) async {
    final List<Album> albums = [];
    try {
      final pb = await getPocketbaseInstance();
      final userId = pb.authStore.record?.id;

      final albumModels = await pb
          .collection('albums')
          .getFullList(
            filter: filteredByUser && userId != null
                ? "userId='$userId'"
                : null,
          );

      for (final record in albumModels) {
        albums.add(
          Album.fromJson(
            record.toJson()
              ..addAll({'album_img': _getFileUrl(pb, record, 'album_img')}),
          ),
        );
      }
      return albums;
    } catch (error) {
      print('Error fetching albums: $error');
      return albums;
    }
  }

  Future<Album?> getAlbumById(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      final record = await pb.collection('albums').getOne(id);
      return Album.fromJson(
        record.toJson()
          ..addAll({'album_img': _getFileUrl(pb, record, 'album_img')}),
      );
    } catch (error) {
      print('Error fetching album by id: $error');
      return null;
    }
  }

  Future<Album?> addAlbum(Album album) async {
    try {
      final pb = await getPocketbaseInstance();
      final userId = pb.authStore.record!.id;

      final files = <http.MultipartFile>[];

      if (album.albumImage != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'album_img',
            await album.albumImage!.readAsBytes(),
            filename: album.albumImage!.uri.pathSegments.last,
          ),
        );
      }

      final albumModel = await pb
          .collection('albums')
          .create(
            body: {
              ...album.toJson(),
              'userId': userId,
              'singer_id': album.singerId,
            },
            files: files,
          );

      return album.copyWith(
        id: albumModel.id,
        albumImgUrl: _getFileUrl(pb, albumModel, 'album_img'),
      );
    } catch (error) {
      print('Error adding album: $error');
      return null;
    }
  }

  Future<Album?> updateAlbum(Album album) async {
    try {
      final pb = await getPocketbaseInstance();
      final files = <http.MultipartFile>[];

      if (album.albumImage != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'album_img',
            await album.albumImage!.readAsBytes(),
            filename: album.albumImage!.uri.pathSegments.last,
          ),
        );
      }

      final albumModel = await pb
          .collection('albums')
          .update(album.id!, body: album.toJson(), files: files);

      return album.copyWith(
        albumImgUrl: album.albumImage != null
            ? _getFileUrl(pb, albumModel, 'album_img')
            : album.albumImgUrl,
      );
    } catch (error) {
      print('Error updating album: $error');
      return null;
    }
  }

  Future<bool> deleteAlbum(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      await pb.collection('albums').delete(id);
      return true;
    } catch (error) {
      print('Error deleting album: $error');
      return false;
    }
  }

  Future<bool> updateActive(String id, bool active) async {
    try {
      final pb = await getPocketbaseInstance();

      await pb.collection('albums').update(id, body: {"is_active": active});

      return true;
    } catch (error) {
      print('Error updating album active status: $error');
      return false;
    }
  }
}
