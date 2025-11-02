import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../models/room.dart';
import '../screens/room_detail_screen.dart';

class InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoChip({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.indigo),
          const SizedBox(width: 6),
          Text(text),
        ],
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  final Room room;
  const RoomCard({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final color = room.isAvailable
        ? Colors.green.shade600
        : Colors.red.shade600;
    final statusText = room.isAvailable
        ? 'Còn ${room.availableSlots} chỗ'
        : 'Hết chỗ';

    return Card(
          elevation: 5,
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              // ✅ Hiển thị loading nhẹ khi điều hướng
              EasyLoading.show(status: 'Đang mở chi tiết...');
              await Future.delayed(const Duration(milliseconds: 600));
              EasyLoading.dismiss();

              // Hiệu ứng điều hướng mềm mại
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 500),
                  pageBuilder: (_, __, ___) => RoomDetailScreen(room: room),
                  transitionsBuilder: (_, animation, __, child) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    ).animate().scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                    );
                  },
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tiêu đề phòng + trạng thái
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${room.name} - ${room.building}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Thông tin người và giới tính
                  Row(
                    children: [
                      InfoChip(
                        icon: Icons.people_outline,
                        text: '${room.currentOccupants}/${room.capacity} người',
                      ),
                      const SizedBox(width: 8),
                      InfoChip(
                        icon: (room.gender == 'Nam')
                            ? Icons.male
                            : Icons.female,
                        text: 'Phòng ${room.gender}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Giá phòng
                  Text(
                    'Giá: ${room.price.toStringAsFixed(0)} VNĐ/tháng',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        // ✅ Thêm hiệu ứng xuất hiện từng thẻ (flutter_animate)
        .animate()
        .fadeIn(duration: 400.ms, curve: Curves.easeIn)
        .slideY(begin: 0.2, end: 0)
        .scale(begin: const Offset(0.98, 0.98), end: const Offset(1, 1));
  }
}
