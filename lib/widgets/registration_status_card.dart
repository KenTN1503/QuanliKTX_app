import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import thư viện intl để format ngày
import '../models/registration.dart'; // Import model

class RegistrationStatusCard extends StatelessWidget {
  final Registration registration; // Sử dụng model, không dùng Map nữa

  const RegistrationStatusCard({super.key, required this.registration});

  // Hàm để lấy màu và icon dựa trên trạng thái
  Map<String, dynamic> _getStatusStyle(String status) {
    // Cập nhật trạng thái để khớp với service ('pending' thay vì 'Chờ duyệt')
    switch (status) {
      case 'approved': // Giả sử admin duyệt là 'approved'
        return {'color': Colors.green, 'icon': Icons.check_circle};
      case 'rejected': // Giả sử admin từ chối là 'rejected'
        return {'color': Colors.red, 'icon': Icons.cancel};
      case 'pending': // Trạng thái 'pending' từ service
      default:
        return {'color': Colors.orange, 'icon': Icons.hourglass_empty};
    }
  }

  // Hàm để dịch trạng thái
  String _translateStatus(String status) {
    switch (status) {
      case 'approved':
        return 'Được chấp nhận';
      case 'rejected':
        return 'Bị từ chối';
      case 'pending':
      default:
        return 'Chờ duyệt';
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusStyle = _getStatusStyle(registration.status);
    final translatedStatus = _translateStatus(registration.status);
    final formattedDate = DateFormat(
      'dd/MM/yyyy',
    ).format(registration.registeredAt.toDate());

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              registration.roomName, // <-- Dùng roomName từ model
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.email_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  registration.userEmail, // <-- Sửa: Dùng userEmail
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ngày đăng ký: $formattedDate', // <-- Sửa: Dùng ngày đăng ký
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Trạng thái:', style: TextStyle(fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusStyle['color'].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        statusStyle['icon'],
                        color: statusStyle['color'],
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        translatedStatus, // <-- Hiển thị trạng thái đã dịch
                        style: TextStyle(
                          color: statusStyle['color'],
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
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
