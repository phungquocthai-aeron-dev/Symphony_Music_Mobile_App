import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/services/local_notifi.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/users_service.dart';

class ProfileSetting extends StatefulWidget {
  final User? user;
  const ProfileSetting({super.key, this.user});

  @override
  State<ProfileSetting> createState() => _ProfileSettingState();
}

class _ProfileSettingState extends State<ProfileSetting> {
  final AuthService _authService = AuthService();
  final UsersService _usersService = UsersService();

  User? _currentUser;
  bool _isLoading = true;
  final _formKey = GlobalKey<FormState>();

  final _fullnameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  DateTime? _dob;
  File? _avatarFile;

  String? _gender;
  String? _dobError;

  @override
  void initState() {
    super.initState();
    _initUser();
  }

  Future<void> _initUser() async {
    if (widget.user != null) {
      _setUser(widget.user!);
    } else {
      final user = await _authService.getFirstUser();
      if (user != null) _setUser(user);
    }
    setState(() => _isLoading = false);
  }

  void _setUser(User user) {
    _currentUser = user;
    _fullnameCtrl.text = user.fullname;
    _phoneCtrl.text = user.phone;
    _gender = user.gender == 'Nam' || user.gender == 'Nữ' ? user.gender : null;
    _dob = user.dob;
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _avatarFile = File(picked.path));
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentUser == null) return;

    setState(() => _isLoading = true);

    final updatedUser = _currentUser!.copyWith(
      fullname: _fullnameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      gender: _gender ?? 'Không xác định',
      dob: _dob,
      avatarFile: _avatarFile,
    );

    final result = await _usersService.updateUser(updatedUser);

    if (mounted) {
      setState(() {
        _currentUser = result ?? _currentUser;
        _isLoading = false;
      });
    }

    if (result != null) {
      await NotificationService.showProfileUpdatedNotification();
      if (mounted) Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Hồ sơ', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: _currentUser == null
          ? const Center(
              child: Text(
                'Không có thông tin người dùng',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // === AVATAR ===
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey[800],
                            backgroundImage: _avatarFile != null
                                ? FileImage(_avatarFile!)
                                : (_currentUser!.avatarUrl.isNotEmpty
                                          ? NetworkImage(
                                              _currentUser!.avatarUrl,
                                            )
                                          : const AssetImage(
                                              'assets/user_avatars/default.jpg',
                                            ))
                                      as ImageProvider,
                          ),
                          const Positioned(
                            bottom: 0,
                            right: 4,
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: Colors.greenAccent,
                              child: Icon(
                                Icons.edit,
                                size: 16,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // === HỌ VÀ TÊN (bắt buộc) ===
                    TextFormField(
                      controller: _fullnameCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Họ và tên",
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white38),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.greenAccent),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng nhập họ và tên';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // === SỐ ĐIỆN THOẠI (tùy chọn, nhưng phải đúng định dạng) ===
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Số điện thoại",
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white38),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.greenAccent),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty)
                          return null; // cho phép trống
                        final phoneRegex = RegExp(r'^0[3|5|7|8|9][0-9]{8}$');
                        if (!phoneRegex.hasMatch(value.trim())) {
                          return 'Số điện thoại không hợp lệ (VD: 0918242085)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // === GIỚI TÍNH - 2 NÚT NAM / NỮ ===
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Giới tính: ',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        const SizedBox(width: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _buildGenderButton('Nam'),
                            const SizedBox(width: 16),
                            _buildGenderButton('Nữ'),
                          ],
                        ),
                      ],
                    ),

                    // === NGÀY SINH ===
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Ngày sinh",
                          style: TextStyle(color: Colors.white70, fontSize: 15),
                        ),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _dob ?? DateTime(2000, 1, 1),
                              firstDate: DateTime(1950),
                              // Chặn ngày hiện tại và tương lai
                              lastDate: DateTime.now().subtract(
                                const Duration(days: 1),
                              ),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.dark(
                                      primary: Colors.greenAccent,
                                      surface: Colors.black,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              setState(() {
                                _dob = picked;
                                _dobError = null;
                              });
                            }
                          },
                          child: Text(
                            _dob != null
                                ? "${_dob!.day}/${_dob!.month}/${_dob!.year}"
                                : "Chọn ngày",
                            style: TextStyle(
                              color: _dobError != null
                                  ? Colors.redAccent
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    // === NÚT LƯU ===
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent[400],
                        foregroundColor: Colors.black,
                        minimumSize: const Size(150, 45),
                      ),
                      onPressed: _saveProfile,
                      child: const Text(
                        'Lưu thay đổi',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(150, 45),
                      ),
                      onPressed: () => context.read<AuthManager>().logout(),
                      child: const Text('Đăng xuất'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGenderButton(String gender) {
    final isSelected = _gender == gender;
    return GestureDetector(
      onTap: () => setState(() => _gender = gender),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.greenAccent : Colors.grey[800],
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? Colors.greenAccent : Colors.grey,
          ),
        ),
        child: Text(
          gender,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
