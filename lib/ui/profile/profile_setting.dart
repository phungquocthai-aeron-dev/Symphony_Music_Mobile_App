import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:symphony_music_app/managers/auth_manager.dart';
import 'package:symphony_music_app/providers/theme_provider.dart';
import 'package:symphony_music_app/services/local_notifi.dart';
import '../../models/user.dart';

class ProfileSetting extends StatefulWidget {
  final User? user;
  const ProfileSetting({super.key, this.user});

  @override
  State<ProfileSetting> createState() => _ProfileSettingState();
}

class _ProfileSettingState extends State<ProfileSetting> {
  late AuthManager _authManager;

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
    _authManager = context.read<AuthManager>();
    _initUser();
  }

  Future<void> _initUser() async {
    if (widget.user != null) {
      _setUser(widget.user!);
    } else {
      final user = await _authManager.user;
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

    final result = await _authManager.updateCurrentUser(updatedUser);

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
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        if (_isLoading) {
          return Scaffold(
            backgroundColor: themeProvider.blackColor,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: themeProvider.blackColor,
          appBar: AppBar(
            backgroundColor: themeProvider.blackColor,
            elevation: 0,
            title: Text(
              'Hồ sơ',
              style: TextStyle(color: themeProvider.whiteColor),
            ),
            centerTitle: true,
          ),
          body: _currentUser == null
              ? Center(
                  child: Text(
                    'Không có thông tin người dùng',
                    style: TextStyle(color: themeProvider.whiteColor),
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
                                backgroundColor: themeProvider.lightGreyColor,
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
                              Positioned(
                                bottom: 0,
                                right: 4,
                                child: CircleAvatar(
                                  radius: 15,
                                  backgroundColor: themeProvider.primaryColor,
                                  child: Icon(
                                    Icons.edit,
                                    size: 16,
                                    color: Colors.white,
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
                          style: TextStyle(color: themeProvider.whiteColor),
                          decoration: InputDecoration(
                            labelText: "Họ và tên",
                            labelStyle: TextStyle(
                              color: themeProvider.lightGreyColor,
                            ),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: themeProvider.darkGreyColor,
                              ),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: themeProvider.primaryColor,
                              ),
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
                          style: TextStyle(color: themeProvider.whiteColor),
                          decoration: InputDecoration(
                            labelText: "Số điện thoại",
                            labelStyle: TextStyle(
                              color: themeProvider.lightGreyColor,
                            ),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: themeProvider.darkGreyColor,
                              ),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: themeProvider.primaryColor,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty)
                              return null; // cho phép trống
                            final phoneRegex = RegExp(
                              r'^0[3|5|7|8|9][0-9]{8}$',
                            );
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
                            Text(
                              'Giới tính: ',
                              style: TextStyle(
                                color: themeProvider.lightGreyColor,
                                fontSize: 16,
                              ),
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
                            Text(
                              "Ngày sinh",
                              style: TextStyle(
                                color: themeProvider.lightGreyColor,
                                fontSize: 15,
                              ),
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
                                        colorScheme: ColorScheme.dark(
                                          primary: themeProvider.primaryColor,
                                          surface: themeProvider.blackColor,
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
                                      : themeProvider.whiteColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        // === NÚT LƯU ===
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeProvider.primaryColor,
                            foregroundColor: Colors.white,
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
                            backgroundColor: themeProvider.lightGreyColor,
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
      },
    );
  }

  Widget _buildGenderButton(String gender) {
    final isSelected = _gender == gender;
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return GestureDetector(
          onTap: () => setState(() => _gender = gender),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? themeProvider.primaryColor
                  : themeProvider.lightGreyColor,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isSelected
                    ? themeProvider.primaryColor
                    : themeProvider.lightGreyColor,
              ),
            ),
            child: Text(
              gender,
              style: TextStyle(
                color: themeProvider.whiteColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      },
    );
  }
}
