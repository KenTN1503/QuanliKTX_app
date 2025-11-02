import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quanlidatphongktx_androi/models/student.dart';
import 'package:quanlidatphongktx_androi/services/firestore_service.dart';
import 'package:quanlidatphongktx_androi/screens/home_screen.dart';
import 'package:quanlidatphongktx_androi/screens/login_screen.dart';
import 'package:quanlidatphongktx_androi/screens/admin/admin_home_screen.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Đợi một chút để Firebase khởi tạo
    await Future.delayed(const Duration(seconds: 1));

    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Không có ai đăng nhập, chuyển đến màn hình Login
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
      return;
    }

    // Đã đăng nhập, kiểm tra vai trò
    try {
      Student? studentProfile = await _firestoreService.getStudentProfile(
        user.uid,
      );

      if (!mounted) return;

      if (studentProfile != null && studentProfile.role == 'admin') {
        // Là Admin, chuyển đến Admin Home
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
        );
      } else {
        // Là Student (hoặc không tìm thấy profile), chuyển đến Student Home
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      // Có lỗi, đẩy về Login
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Màn hình loading tạm thời
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
