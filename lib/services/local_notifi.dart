import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/song.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> showFavoriteAddedNotification(Song song) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'favorite_channel',
          'Yêu thích',
          channelDescription:
              'Thông báo khi thêm bài hát vào danh sách yêu thích',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
          showWhen: true,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _plugin.show(
      song.id.hashCode,
      'Đã thêm vào yêu thích',
      ' ${song.songName} - ${song.author}',
      details,
      payload: song.id.toString(),
    );
  }

  static Future<void> showProfileUpdatedNotification() async {
    const AndroidNotificationDetails
    androidDetails = AndroidNotificationDetails(
      'profile_update_channel',
      'Cập nhật tài khoản',
      channelDescription:
          'Thông báo khi người dùng cập nhật thông tin tài khoản thành công',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
      showWhen: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _plugin.show(
      1001,
      'Cập nhật thành công ',
      'Thông tin tài khoản của bạn đã được cập nhật.',
      details,
    );
  }
}
