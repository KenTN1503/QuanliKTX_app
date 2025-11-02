import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quanlidatphongktx_androi/models/registration.dart';
import 'package:quanlidatphongktx_androi/services/firestore_service.dart';

class AdminRequestCard extends StatelessWidget {
  final Registration registration;
  final FirestoreService firestoreService;

  const AdminRequestCard({
    super.key,
    required this.registration,
    required this.firestoreService,
  });

  void _showLoadingDialog(BuildContext context, String text) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Text(text),
          ],
        ),
      ),
    );
  }

  // --- SỬA LỖI LOGIC "XOAY VÒNG" ---
  void _updateStatus(BuildContext context, String newStatus) async {
    // 1. Lưu lại Navigator và ScaffoldMessenger TRƯỚC khi gọi await
    //    Vì 'context' của widget này có thể bị hủy sau khi await.
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState scaffoldMessenger = ScaffoldMessenger.of(
      context,
    );

    _showLoadingDialog(context, 'Đang cập nhật...');
    try {
      // 2. Chờ Firebase cập nhật
      await firestoreService.updateRegistrationStatus(
        registration.id,
        newStatus,
      );

      // 3. Dùng các biến đã lưu để đóng dialog và hiển thị snackbar
      //    Điều này đảm bảo dialog LUÔN LUÔN được đóng.
      navigator.pop(); // Đóng dialog
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            'Đã ${newStatus == 'approved' ? 'chấp nhận' : 'từ chối'} yêu cầu.',
          ),
          backgroundColor: newStatus == 'approved' ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      // 4. Dùng các biến đã lưu nếu có lỗi
      navigator.pop(); // Đóng dialog
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    }
  }
  // --- KẾT THÚC SỬA LỖI ---

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat(
      'dd/MM/yyyy HH:mm',
    ).format(registration.registeredAt.toDate());

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Phòng: ${registration.roomName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Sinh viên: ${registration.userEmail}'),
            Text('Ngày đăng ký: $formattedDate'),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _updateStatus(context, 'rejected'),
                  icon: const Icon(Icons.close),
                  label: const Text('Từ chối'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[700],
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _updateStatus(context, 'approved'),
                  icon: const Icon(Icons.check),
                  label: const Text('Chấp nhận'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
