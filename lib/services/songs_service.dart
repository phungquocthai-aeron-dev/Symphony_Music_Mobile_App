import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';
import '../models/song.dart';
import '../utils/pocketbase_client.dart';

class SongsService {
  String _getFileUrl(PocketBase pb, RecordModel record, String fieldName) {
    final fileName = record.getStringValue(fieldName);
    if (fileName.isEmpty) return '';
    return pb.files.getUrl(record, fileName).toString();
  }

  // CRUD
  Future<Song?> getSongById(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      final record = await pb.collection('songs').getOne(id);
      return Song.fromJson(
        record.toJson()..addAll({
          'song_file': _getFileUrl(pb, record, 'song_file'),
          'song_img': _getFileUrl(pb, record, 'song_img'),
          'lrc_file': _getFileUrl(pb, record, 'lrc_file'),
          'lyric_file': _getFileUrl(pb, record, 'lyric_file'),
        }),
      );
    } catch (error) {
      print('Error fetching song by id: $error');
      return null;
    }
  }

  Future<Song?> addSong(Song song) async {
    try {
      final pb = await getPocketbaseInstance();
      final userId = pb.authStore.record!.id;

      final now = DateTime.now();

      song = song.copyWith(totalListens: 0, isActive: true, createdAt: now);

      final singerRecord = await pb
          .collection('singers')
          .getFirstListItem('userId="$userId"');
      final defaultSingerId = singerRecord.id;

      final finalSingerIds = {...song.singerIds, defaultSingerId}.toList();

      final files = <http.MultipartFile>[];

      if (song.songFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'song_file',
            await song.songFile!.readAsBytes(),
            filename: song.songFile!.uri.pathSegments.last,
          ),
        );
      }

      if (song.songImage != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'song_img',
            await song.songImage!.readAsBytes(),
            filename: song.songImage!.uri.pathSegments.last,
          ),
        );
      }

      if (song.lrcFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'lrc_file',
            await song.lrcFile!.readAsBytes(),
            filename: song.lrcFile!.uri.pathSegments.last,
          ),
        );
      }

      if (song.lyricFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'lyric_file',
            await song.lyricFile!.readAsBytes(),
            filename: song.lyricFile!.uri.pathSegments.last,
          ),
        );
      }

      final createdModel = await pb
          .collection('songs')
          .create(
            body: {...song.toJson(), 'singer_ids': finalSingerIds},
            files: files,
          );

      final fullSongModel = await pb
          .collection('songs')
          .getOne(createdModel.id);

      return Song.fromJson(fullSongModel.toJson());
    } catch (error) {
      print('Error adding song: $error');
      return null;
    }
  }

  Future<List<Song>> fetchSongs() async {
    final List<Song> songs = [];

    try {
      final pb = await getPocketbaseInstance();

      final songModels = await pb.collection('songs').getFullList();

      for (final record in songModels) {
        songs.add(
          Song.fromJson(
            record.toJson()..addAll({
              'song_file': _getFileUrl(pb, record, 'song_file'),
              'song_img': _getFileUrl(pb, record, 'song_img'),
              'lrc_file': _getFileUrl(pb, record, 'lrc_file'),
              'lyric_file': _getFileUrl(pb, record, 'lyric_file'),
            }),
          ),
        );
      }

      return songs;
    } catch (error) {
      print('Error fetching songs: $error');
      return songs;
    }
  }

  Future<bool> updateActive(String id, bool active) async {
    try {
      final pb = await getPocketbaseInstance();

      await pb.collection('songs').update(id, body: {"is_active": active});

      return true;
    } catch (error) {
      print('Error updating active status: $error');
      return false;
    }
  }

  Future<Song?> updateSong(Song song) async {
    try {
      final pb = await getPocketbaseInstance();

      final files = <http.MultipartFile>[];

      if (song.songImage != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'song_img',
            await song.songImage!.readAsBytes(),
            filename: song.songImage!.uri.pathSegments.last,
          ),
        );
      }

      if (song.lrcFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'lrc_file',
            await song.lrcFile!.readAsBytes(),
            filename: song.lrcFile!.uri.pathSegments.last,
          ),
        );
      }

      if (song.lyricFile != null) {
        files.add(
          http.MultipartFile.fromBytes(
            'lyric_file',
            await song.lyricFile!.readAsBytes(),
            filename: song.lyricFile!.uri.pathSegments.last,
          ),
        );
      }

      final songModel = await pb
          .collection('songs')
          .update(song.id!, body: song.toJson(), files: files);

      return song.copyWith(
        songImgUrl: song.songImage != null
            ? _getFileUrl(pb, songModel, 'song_img')
            : song.songImgUrl,
        lrcFileUrl: song.lrcFile != null
            ? _getFileUrl(pb, songModel, 'lrc_file')
            : song.lrcFileUrl,
        lyricFileUrl: song.lyricFile != null
            ? _getFileUrl(pb, songModel, 'lyric_file')
            : song.lyricFileUrl,
      );
    } catch (error) {
      print('Error updating song: $error');
      return null;
    }
  }

  Future<bool> deleteSong(String id) async {
    try {
      final pb = await getPocketbaseInstance();
      await pb.collection('songs').delete(id);
      return true;
    } catch (error) {
      print('Error deleting song: $error');
      return false;
    }
  }

  Future<List<Song>> fetchSongsByIds(List<String> ids) async {
    final List<Song> songs = [];
    if (ids.isEmpty) return songs;

    try {
      final pb = await getPocketbaseInstance();
      final baseUrl = pb.baseUrl;

      for (final id in ids) {
        final record = await pb.collection('songs').getOne(id);

        // ✅ Lấy tên file
        final songFile = record.getStringValue('song_file');
        final songImg = record.getStringValue('song_img');
        final lrcFile = record.getStringValue('lrc_file');
        final lyricFile = record.getStringValue('lyric_file');

        String buildFileUrl(String? fileName) {
          if (fileName == null || fileName.isEmpty) return '';
          if (fileName.startsWith('http')) return fileName;
          return "$baseUrl/api/files/songs/$id/$fileName";
        }

        songs.add(
          Song.fromJson({
            ...record.toJson(),
            'song_file': buildFileUrl(songFile),
            'song_img': buildFileUrl(songImg),
            'lrc_file': buildFileUrl(lrcFile),
            'lyric_file': buildFileUrl(lyricFile),
          }),
        );
      }

      return songs;
    } catch (e) {
      print('Error fetching songs by ids: $e');
      return songs;
    }
  }

  Future<bool> updateTotalListens(String id, int newTotal) async {
    try {
      final pb = await getPocketbaseInstance();

      await pb
          .collection('songs')
          .update(id, body: {"total_listens": newTotal});

      return true;
    } catch (e) {
      print("Lỗi! Cập nhật tăng lượt nghe bài hát thất bại: $e");
      return false;
    }
  }

  Future<List<Song>> getOwnerSongs(String userId) async {
    final List<Song> songs = [];
    try {
      final pb = await getPocketbaseInstance();

      final singerRecord = await pb
          .collection('singers')
          .getFirstListItem('userId="$userId"');

      final singerId = singerRecord.id;

      final songRecords = await pb.collection('songs').getFullList();

      for (final record in songRecords) {
        final song = Song.fromJson(
          record.toJson()..addAll({
            'song_file': _getFileUrl(pb, record, 'song_file'),
            'song_img': _getFileUrl(pb, record, 'song_img'),
            'lrc_file': _getFileUrl(pb, record, 'lrc_file'),
            'lyric_file': _getFileUrl(pb, record, 'lyric_file'),
          }),
        );

        if (song.singerIds.contains(singerId)) {
          songs.add(song);
        }
      }

      return songs;
    } catch (e) {
      print('Error fetching owner songs: $e');
      return songs;
    }
  }
}
