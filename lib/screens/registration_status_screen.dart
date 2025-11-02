import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import FirebaseAuth
import '../models/registration.dart';
import '../services/firestore_service.dart';
import '../widgets/registration_status_card.dart'; // Import cái thẻ card

class RegistrationStatusScreen extends StatefulWidget {
  const RegistrationStatusScreen({super.key});

  @override
  State<RegistrationStatusScreen> createState() =>
      _RegistrationStatusScreenState();
}

class _RegistrationStatusScreenState extends State<RegistrationStatusScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String? _studentId;

  @override
  void initState() {
    super.initState();
    // Tự động lấy ID của sinh viên đang đăng nhập
    _studentId = FirebaseAuth.instance.currentUser?.uid;
  }

  @override
  Widget build(BuildContext context) {
    // Nếu không lấy được ID (ví dụ: chưa đăng nhập), dùng ID test
    final String currentStudentId = _studentId ?? "your_test_student_id_ABC";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trạng thái đăng ký'),
        backgroundColor: Colors.blueAccent,
      ),
      body: StreamBuilder<List<Registration>>(
        // Sử dụng phương thức mới của service
        stream: _firestoreService.getRegistrationsStream(currentStudentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Đã xảy ra lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Bạn chưa đăng ký phòng nào.'));
          }

          final registrations = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: registrations.length,
            itemBuilder: (context, index) {
              // Gọi widget Card
              return RegistrationStatusCard(registration: registrations[index]);
            },
          );
        },
      ),
    );
  }
}
