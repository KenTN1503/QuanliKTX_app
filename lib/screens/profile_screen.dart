import 'package:animate_do/animate_do.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import './edit_profile_screen.dart';
import './login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final firestoreService = FirestoreService();
    final user = authService.user;

    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Thông tin cá nhân',
          style: GoogleFonts.lato(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        elevation: 0,
        actions: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.userPen, color: Colors.white),
            onPressed: () async {
              final student = await firestoreService.getStudentProfile(
                user.uid,
              );
              if (context.mounted && student != null) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => EditProfileScreen(student: student),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<Student?>(
        future: firestoreService.getStudentProfile(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SpinKitFadingCube(color: Colors.indigo, size: 50.0),
            );
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text(
                'Không thể tải thông tin sinh viên.',
                style: TextStyle(color: Colors.black54),
              ),
            );
          }

          final student = snapshot.data!;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  Pulse(
                    delay: const Duration(milliseconds: 400),
                    child: const CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.indigo,
                      child: Icon(Icons.person, size: 70, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    student.fullName ?? 'Chưa cập nhật họ tên',
                    style: GoogleFonts.lato(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    student.email,
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Divider(thickness: 1.2),
                  const SizedBox(height: 10),

                  // Thông tin cá nhân
                  FadeInUp(
                    from: 30,
                    delay: const Duration(milliseconds: 700),
                    child: InfoTile(
                      icon: FontAwesomeIcons.idBadge,
                      title: 'MSSV',
                      subtitle: student.studentId ?? 'Chưa cập nhật',
                    ),
                  ),
                  FadeInUp(
                    from: 30,
                    delay: const Duration(milliseconds: 750),
                    child: InfoTile(
                      icon: FontAwesomeIcons.venusMars,
                      title: 'Giới tính',
                      subtitle: student.gender ?? 'Chưa cập nhật',
                    ),
                  ),
                  FadeInUp(
                    from: 30,
                    delay: const Duration(milliseconds: 800),
                    child: InfoTile(
                      icon: FontAwesomeIcons.school,
                      title: 'Khoa',
                      subtitle: student.faculty ?? 'Chưa cập nhật',
                    ),
                  ),
                  FadeInUp(
                    from: 30,
                    delay: const Duration(milliseconds: 850),
                    child: InfoTile(
                      icon: FontAwesomeIcons.phone,
                      title: 'Số điện thoại',
                      subtitle: student.phoneNumber ?? 'Chưa cập nhật',
                    ),
                  ),

                  const SizedBox(height: 30),
                  const Divider(thickness: 1.2),
                  const SizedBox(height: 20),

                  FadeInUp(
                    from: 40,
                    delay: const Duration(milliseconds: 1000),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const FaIcon(FontAwesomeIcons.rightFromBracket),
                        label: Text(
                          'Đăng xuất',
                          style: GoogleFonts.lato(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          await authService.signOut();
                          if (!context.mounted) return;
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (Route<dynamic> route) => false,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: FaIcon(icon, color: Colors.indigo),
      title: Text(
        title,
        style: GoogleFonts.lato(
          color: Colors.grey[700],
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.roboto(fontSize: 16, color: Colors.black87),
      ),
    );
  }
}
