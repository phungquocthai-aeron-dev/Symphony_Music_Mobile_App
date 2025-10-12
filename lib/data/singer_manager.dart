import '../../models/singer.dart';

class SingerManager {
  final List<Singer> _singers = [
    Singer(
      singerId: 1,
      stageName: 'DALAB',
      singerAvatar: 'assets/singer_avatars/dalab.jpg',
    ),
    Singer(
      singerId: 2,
      stageName: 'Đen Vâu',
      singerAvatar: 'assets/singer_avatars/denvau.jpg',
    ),
    Singer(
      singerId: 3,
      stageName: 'Đạt Long Vinh',
      singerAvatar: 'assets/singer_avatars/datlongvinh.jpg',
    ),
    Singer(
      singerId: 4,
      stageName: 'JustaTee',
      singerAvatar: 'assets/singer_avatars/justatee.jpg',
    ),
    Singer(
      singerId: 5,
      stageName: 'Mr.Remix',
      singerAvatar: 'assets/singer_avatars/mrremixjpg',
    ),
    Singer(
      singerId: 6,
      stageName: 'Vicetone',
      singerAvatar: 'assets/singer_avatars/vicetone.jpg',
    ),
    Singer(
      singerId: 7,
      stageName: 'Phong Max',
      singerAvatar: 'assets/singer_avatars/phongmax.jpg',
    ),
    Singer(
      singerId: 8,
      stageName: 'Bùi Trường Linh',
      singerAvatar: 'assets/singer_avatars/buitruonglinh.jpg',
    ),
    Singer(
      singerId: 9,
      stageName: 'Phương Ly',
      singerAvatar: 'assets/singer_avatars/phuongly.jpg',
    ),
    Singer(
      singerId: 10,
      stageName: 'Miu Lê',
      singerAvatar: 'assets/singer_avatars/miule.jpg',
    ),
    Singer(
      singerId: 11,
      stageName: 'Tăng Duy Tân',
      singerAvatar: 'assets/singer_avatars/tangduytan.jpg',
    ),
    Singer(
      singerId: 12,
      stageName: 'Phát Huy T4',
      singerAvatar: 'assets/singer_avatars/phathuyt4.jpg',
    ),
    Singer(
      singerId: 13,
      stageName: 'B Ray',
      singerAvatar: 'assets/singer_avatars/bray.jpg',
    ),
  ];

  List<Singer> get singers => [..._singers];

  Singer? findById(int id) {
    try {
      return _singers.firstWhere((s) => s.singerId == id);
    } catch (_) {
      return null;
    }
  }
}
