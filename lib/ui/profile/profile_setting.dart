import 'package:flutter/material.dart';
import '../../models/user.dart';

class ProfileSetting extends StatelessWidget {
  final User? user;

  const ProfileSetting({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Hồ sơ', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: const AssetImage(
                'assets/user_avatars/user_avatar.jpg',
              ),
              backgroundColor: Colors.grey[800],
            ),
            const SizedBox(height: 16),

            Text(
              user?.fullname ?? 'Khách',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              user?.email ?? 'Chưa có thông tin người dùng',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
            const SizedBox(height: 24),

            if (user != null) ...[
              _buildInfoRow("Số điện thoại", user!.phone),
              _buildInfoRow("Giới tính", user!.gender),
              _buildInfoRow(
                "Ngày sinh",
                "${user!.dob.day}/${user!.dob.month}/${user!.dob.year}",
              ),
              _buildInfoRow("Ngày tạo", user!.createdAt.toLocal().toString()),
            ] else ...[
              _buildInfoRow("Số điện thoại", "—"),
              _buildInfoRow("Giới tính", "—"),
              _buildInfoRow("Ngày sinh", "—"),
              _buildInfoRow("Ngày tạo", "—"),
            ],

            const SizedBox(height: 32),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent[400],
                foregroundColor: Colors.black,
                minimumSize: const Size(150, 45),
              ),
              onPressed: () {
                //bla bla
              },
              child: Text(user != null ? 'Đăng xuất' : 'Đăng nhập'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
