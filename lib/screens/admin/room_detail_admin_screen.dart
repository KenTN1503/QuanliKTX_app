import 'package:flutter/material.dart';
import '../../models/room.dart';

class RoomDetailAdminScreen extends StatelessWidget {
  final Room room;

  const RoomDetailAdminScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(room.name), backgroundColor: Colors.indigo),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (room.imageUrl != null)
              Image.network(room.imageUrl!, height: 200, fit: BoxFit.cover),
            const SizedBox(height: 16),
            Text('Tòa: ${room.building}', style: const TextStyle(fontSize: 18)),
            Text(
              'Giới tính: ${room.gender}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'Sức chứa: ${room.currentOccupants}/${room.capacity}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'Giá thuê: ${room.price.toStringAsFixed(0)} VNĐ/tháng',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            const Text(
              'Tiện ích:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            for (var item in room.amenities)
              Text('- $item', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
