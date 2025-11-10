import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  final _genderCtrl = TextEditingController();
  DateTime? _dob;

  File? _avatarFile;

  @override
  void initState() {
    super.initState();
    _initUser();
  }

  Future<void> _initUser() async {
    // ✅ Nếu có user được truyền vào, dùng luôn
    if (widget.user != null) {
      _setUser(widget.user!);
    } else {
      // ✅ Nếu không, fallback sang user đầu tiên (đang đăng nhập)
      final user = await _authService.getFirstUser();
      if (user != null) _setUser(user);
    }

    setState(() => _isLoading = false);
  }

  void _setUser(User user) {
    _currentUser = user;
    _fullnameCtrl.text = user.fullname;
    _phoneCtrl.text = user.phone;
    _genderCtrl.text = user.gender;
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
    if (_formKey.currentState?.validate() != true) return;
    if (_currentUser == null) return;

    setState(() => _isLoading = true);

    final updatedUser = _currentUser!.copyWith(
      fullname: _fullnameCtrl.text,
      phone: _phoneCtrl.text,
      gender: _genderCtrl.text,
      dob: _dob ?? DateTime.now(),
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cập nhật thành công!')));

      if (mounted) {
        Navigator.pop(context, result);
      }
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cập nhật thất bại!')));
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
                    const SizedBox(height: 16),

                    _buildTextField("Họ và tên", _fullnameCtrl),
                    _buildTextField("Số điện thoại", _phoneCtrl),
                    _buildTextField("Giới tính", _genderCtrl),

                    const SizedBox(height: 8),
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
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setState(() => _dob = picked);
                            }
                          },
                          child: Text(
                            _dob != null
                                ? "${_dob!.day}/${_dob!.month}/${_dob!.year}"
                                : "Chọn ngày",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent[400],
                        foregroundColor: Colors.black,
                        minimumSize: const Size(150, 45),
                      ),
                      onPressed: _saveProfile,
                      child: const Text('Lưu thay đổi'),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(150, 45),
                      ),
                      onPressed: () async {
                        await _authService.logout();
                        if (mounted) {
                          Navigator.pop(context);
                        }
                      },
                      child: const Text('Đăng xuất'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white38),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.greenAccent),
          ),
        ),
      ),
    );
  }
}
