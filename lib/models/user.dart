import 'dart:io';

class User {
  final String id;
  final String fullname;
  final String phone;
  final String email;
  final String password;
  final DateTime dob;
  final String gender;
  final DateTime createdAt;
  final String role;
  final bool isActive;
  final File? avatarFile;
  final String avatarUrl;

  User({
    required this.id,
    required this.fullname,
    required this.phone,
    required this.email,
    required this.password,
    required this.dob,
    required this.gender,
    required this.createdAt,
    required this.role,
    required this.isActive,
    this.avatarFile,
    this.avatarUrl = '',
  });

  User copyWith({
    String? id,
    String? fullname,
    String? phone,
    String? email,
    String? password,
    DateTime? dob,
    String? gender,
    DateTime? createdAt,
    String? role,
    bool? isActive,
    File? avatarFile,
    String? avatarUrl,
  }) {
    return User(
      id: id ?? this.id,
      fullname: fullname ?? this.fullname,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      avatarFile: avatarFile ?? this.avatarFile,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullname': fullname,
      'phone': phone,
      'email': email,
      'password': password,
      'dob': dob.toIso8601String(),
      'gender': gender,
      'created_at': createdAt.toIso8601String(),
      'role': role,
      'is_active': isActive,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      fullname: json['fullname'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      dob: json['dob'] != null
          ? DateTime.parse(json['dob'])
          : DateTime(2000, 1, 1),
      gender: json['gender'] ?? 'Không xác định',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      role: json['role'] ?? 'USER',
      isActive: json['is_active'] ?? true,
      avatarUrl: json['avatar'] ?? '',
    );
  }

  bool hasAvatar() {
    return avatarFile != null || avatarUrl.isNotEmpty;
  }
}
