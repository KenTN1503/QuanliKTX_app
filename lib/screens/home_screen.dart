import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../models/room.dart';
import '../widgets/room_card.dart';
import './profile_screen.dart';
import './registration_status_screen.dart';
import './chat_screen.dart'; // ✅ THÊM DÒNG NÀY

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Stream<List<Room>> getRoomsStream() {
    print('🔍 Bắt đầu lấy danh sách phòng từ Firestore...');
    return FirebaseFirestore.instance.collection('Room').snapshots().map((
      snapshot,
    ) {
      print('📄 Số lượng documents: ${snapshot.docs.length}');
      return snapshot.docs.map((doc) {
        final data = doc.data();
        print('📦 Dữ liệu: $data');
        return Room.fromFirestore(doc);
      }).toList();
    });
  }

  int _selectedIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const RegistrationStatusScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách phòng KTX'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline), // ✅ Nút chat ở AppBar
            tooltip: 'Chat với Admin',
            onPressed: () {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vui lòng đăng nhập để chat với Admin'),
                  ),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    userId: user.uid,
                    studentName: user.displayName ?? 'Người dùng',
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              EasyLoading.show(status: 'Đang tải lại...');
              await Future.delayed(const Duration(seconds: 1));
              EasyLoading.dismiss();
            },
          ),
        ],
      ),

      // ✅ Dữ liệu danh sách phòng
      body: StreamBuilder<List<Room>>(
        stream: getRoomsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return ListView.builder(
              itemCount: 6,
              itemBuilder: (context, index) {
                return Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 100,
                    margin: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            );
          }

          if (snapshot.hasError) {
            return const Center(child: Text('❌ Lỗi khi tải dữ liệu phòng.'));
          }

          final rooms = snapshot.data ?? [];
          if (rooms.isEmpty) {
            return const Center(
              child: Text('Hiện chưa có phòng nào trong hệ thống.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              return RoomCard(room: rooms[index])
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.2, end: 0)
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1, 1),
                  );
            },
          );
        },
      ),

      // ✅ Thêm nút Chat nổi ở góc phải dưới
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Vui lòng đăng nhập để chat với Admin'),
              ),
            );
            return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                userId: user.uid,
                studentName: user.displayName ?? 'Người dùng',
              ),
            ),
          );
        },
        backgroundColor: Colors.indigo,
        icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
        label: const Text(
          'Chat với Admin',
          style: TextStyle(color: Colors.white),
        ),
      ),

      // ✅ Thanh điều hướng dưới
      bottomNavigationBar: ConvexAppBar(
        backgroundColor: Colors.indigo,
        items: const [
          TabItem(icon: Icons.home, title: 'Trang chủ'),
          TabItem(icon: Icons.person, title: 'Cá nhân'),
          TabItem(icon: Icons.checklist, title: 'Trạng thái'),
        ],
        initialActiveIndex: _selectedIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
