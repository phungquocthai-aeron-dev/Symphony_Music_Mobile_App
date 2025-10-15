import '../../models/singer.dart';

class SingerManager {
  final List<Singer> _singers = [
    Singer(
      singerId: 1,
      stageName: 'DALAB',
      singerAvatar: 'assets/singer_avatars/dalab.jpg',
      userId: 9,
    ),
    Singer(
      singerId: 2,
      stageName: 'Đen Vâu',
      singerAvatar: 'assets/singer_avatars/denvau.jpg',
      userId: 10,
    ),
    Singer(
      singerId: 3,
      stageName: 'Đạt Long Vinh',
      singerAvatar: 'assets/singer_avatars/datlongvinh.jpg',
      userId: 11,
    ),
    Singer(
      singerId: 4,
      stageName: 'JustaTee',
      singerAvatar: 'assets/singer_avatars/justatee.jpg',
      userId: 12,
    ),
    Singer(
      singerId: 5,
      stageName: 'Mr.Remix',
      singerAvatar: 'assets/singer_avatars/mrremixjpg',
      userId: 13,
    ),
    Singer(
      singerId: 6,
      stageName: 'Vicetone',
      singerAvatar: 'assets/singer_avatars/vicetone.jpg',
      userId: 14,
    ),
    Singer(
      singerId: 7,
      stageName: 'Phong Max',
      singerAvatar: 'assets/singer_avatars/phongmax.jpg',
      userId: 15,
    ),
    Singer(
      singerId: 8,
      stageName: 'Bùi Trường Linh',
      singerAvatar: 'assets/singer_avatars/buitruonglinh.jpg',
      userId: 16,
    ),
    Singer(
      singerId: 9,
      stageName: 'Phương Ly',
      singerAvatar: 'assets/singer_avatars/phuongly.jpg',
      userId: 17,
    ),
    Singer(
      singerId: 10,
      stageName: 'Miu Lê',
      singerAvatar: 'assets/singer_avatars/miule.jpg',
      userId: 18,
    ),
    Singer(
      singerId: 11,
      stageName: 'Tăng Duy Tân',
      singerAvatar: 'assets/singer_avatars/tangduytan.jpg',
      userId: 19,
    ),
    Singer(
      singerId: 12,
      stageName: 'Phát Huy T4',
      singerAvatar: 'assets/singer_avatars/phathuyt4.jpg',
      userId: 20,
    ),
    Singer(
      singerId: 13,
      stageName: 'B Ray',
      singerAvatar: 'assets/singer_avatars/bray.jpg',
      userId: 21,
    ),
    Singer(
      singerId: 14,
      stageName: 'Masew',
      singerAvatar: 'assets/singer_avatars/masew.jpg',
      userId: 22,
    ),
    Singer(
      singerId: 15,
      stageName: 'Quang Lê',
      singerAvatar: 'assets/singer_avatars/quangle.jpg',
      userId: 23,
    ),
    Singer(
      singerId: 16,
      stageName: 'Lệ Quyên',
      singerAvatar: 'assets/singer_avatars/lequyen.jpg',
      userId: 24,
    ),
    Singer(
      singerId: 17,
      stageName: 'Tố My',
      singerAvatar: 'assets/singer_avatars/tomy.jpg',
      userId: 25,
    ),
    Singer(
      singerId: 18,
      stageName: 'Sơn Tùng M-TP',
      singerAvatar: 'assets/singer_avatars/sontungmtp.jpg',
      userId: 26,
    ),
    Singer(
      singerId: 19,
      stageName: 'Lana Del Rey',
      singerAvatar: 'assets/singer_avatars/lanadelrey.jpg',
      userId: 27,
    ),
    Singer(
      singerId: 20,
      stageName: 'Nhật Phong',
      singerAvatar: 'assets/singer_avatars/nhatphong.jpg',
      userId: 28,
    ),
    Singer(
      singerId: 21,
      stageName: 'Tiểu Muội Màn Thầu',
      singerAvatar: 'assets/singer_avatars/tieumuoimanthau.jpg',
      userId: 29,
    ),
  ];

  List<Singer> get singers => [..._singers];

  Singer findById(int id) {
    return _singers.firstWhere(
      (s) => s.singerId == id,
      orElse: () => throw Exception("Không tìm thấy ca sĩ"),
    );
  }

  Singer findByUserId(int id) {
    return _singers.firstWhere(
      (s) => s.userId == id,
      orElse: () => throw Exception("Không tìm thấy ca sĩ"),
    );
  }

  List<Singer> findByIds(List<int> ids) {
    return _singers.where((s) => ids.contains(s.singerId)).toList();
  }
}
