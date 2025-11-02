import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quanlidatphongktx_androi/screens/admin/admin_approve_requests_screen.dart';
import 'package:quanlidatphongktx_androi/screens/admin/admin_manage_rooms_screen.dart';
import 'package:quanlidatphongktx_androi/screens/admin/admin_statistics_screen.dart';
import 'package:quanlidatphongktx_androi/screens/admin/chat_list_screen.dart';
import 'package:quanlidatphongktx_androi/screens/login_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16.0),
        childAspectRatio: 1.2,
        mainAxisSpacing: 16.0,
        crossAxisSpacing: 16.0,
        children: [
          _buildMenuCard(
            context,
            'Duyệt Đăng Ký',
            Icons.checklist_rtl,
            Colors.orange,
            () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AdminApproveRequestsScreen(),
                ),
              );
            },
          ),
          _buildMenuCard(
            context,
            'Quản Lý Phòng',
            Icons.hotel,
            Colors.blue,
            () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AdminManageRoomsScreen(),
                ),
              );
            },
          ),
          _buildMenuCard(
            context,
            'Thống Kê',
            Icons.pie_chart,
            Colors.green,
            () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AdminStatisticsScreen(),
                ),
              );
            },
          ),
          _buildMenuCard(
            context,
            '💬 Chat với Người Dùng',
            Icons.chat_bubble_outline,
            Colors.purple,
            () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AdminChatList()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
