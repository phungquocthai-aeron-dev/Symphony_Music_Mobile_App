class User {
  int userId;
  String fullname;
  String phone;
  String email;
  String password;
  DateTime dob;
  String gender;
  DateTime createdAt;
  String role;
  bool isActive;
  String avatar;

  User({
    required this.userId,
    required this.fullname,
    required this.phone,
    required this.email,
    required this.password,
    required this.dob,
    required this.gender,
    required this.createdAt,
    required this.role,
    required this.isActive,
    required this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    userId: json['user_id'],
    fullname: json['fullname'],
    phone: json['phone'],
    email: json['email'],
    password: json['password'],
    dob: DateTime.parse(json['dob']),
    gender: json['gender'],
    createdAt: DateTime.parse(json['created_at']),
    role: json['role'],
    isActive: json['is_active'],
    avatar: json['avatar'],
  );

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'fullname': fullname,
    'phone': phone,
    'email': email,
    'password': password,
    'dob': dob.toIso8601String(),
    'gender': gender,
    'created_at': createdAt.toIso8601String(),
    'role': role,
    'is_active': isActive,
    'avatar': avatar,
  };

  factory User.empty() => User(
    userId: 0,
    fullname: 'Chưa có tên người dùng',
    phone: '',
    email: '',
    password: '',
    dob: DateTime(2000, 1, 1),
    gender: 'Không xác định',
    createdAt: DateTime.now(),
    role: 'Người dùng',
    isActive: false,
    avatar: '',
  );
}
