import 'package:flutter/material.dart';
import 'package:quanlidatphongktx_androi/models/registration.dart';
import 'package:quanlidatphongktx_androi/services/firestore_service.dart';
import 'package:quanlidatphongktx_androi/widgets/admin_request_card.dart';

class AdminApproveRequestsScreen extends StatelessWidget {
  const AdminApproveRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Duyệt Yêu Cầu Đăng Ký')),
      body: StreamBuilder<List<Registration>>(
        // Chỉ lấy các đơn đang 'pending'
        stream: firestoreService.getRegistrationsByStatus('pending'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Không có yêu cầu nào đang chờ duyệt.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final requests = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              return AdminRequestCard(
                registration: requests[index],
                firestoreService: firestoreService,
              );
            },
          );
        },
      ),
    );
  }
}
