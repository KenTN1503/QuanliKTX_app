import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/room.dart';

class AdminManageRoomsScreen extends StatefulWidget {
  const AdminManageRoomsScreen({super.key});

  @override
  State<AdminManageRoomsScreen> createState() => _AdminManageRoomsScreenState();
}

class _AdminManageRoomsScreenState extends State<AdminManageRoomsScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // -------------------------------
  // Hàm xoá phòng
  // -------------------------------
  Future<void> _deleteRoom(String id) async {
    await _db.collection('Room').doc(id).delete();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã xóa phòng thành công!')));
  }

  // -------------------------------
  // Hàm thêm / chỉnh sửa phòng
  // -------------------------------
  Future<void> _showRoomDialog({Room? room}) async {
    final nameController = TextEditingController(text: room?.name ?? '');
    final buildingController = TextEditingController(
      text: room?.building ?? '',
    );
    final capacityController = TextEditingController(
      text: room?.capacity.toString() ?? '',
    );
    final occupantsController = TextEditingController(
      text: room?.currentOccupants.toString() ?? '',
    );
    final genderController = TextEditingController(text: room?.gender ?? '');
    final priceController = TextEditingController(
      text: room?.price.toString() ?? '',
    );
    final amenitiesController = TextEditingController(
      text: room?.amenities.join(', ') ?? '',
    );

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(room == null ? 'Thêm Phòng' : 'Cập Nhật Phòng'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên phòng'),
              ),
              TextField(
                controller: buildingController,
                decoration: const InputDecoration(labelText: 'Toà nhà'),
              ),
              TextField(
                controller: capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Sức chứa'),
              ),
              TextField(
                controller: occupantsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Số người hiện tại',
                ),
              ),
              TextField(
                controller: genderController,
                decoration: const InputDecoration(
                  labelText: 'Giới tính (Nam/Nữ)',
                ),
              ),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Giá phòng'),
              ),
              TextField(
                controller: amenitiesController,
                decoration: const InputDecoration(
                  labelText: 'Tiện nghi (cách nhau bằng dấu phẩy)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          ElevatedButton(
            onPressed: () async {
              final data = {
                'name': nameController.text.trim(),
                'building': buildingController.text.trim(),
                'capacity': int.tryParse(capacityController.text) ?? 0,
                'currentOccupants': int.tryParse(occupantsController.text) ?? 0,
                'gender': genderController.text.trim(),
                'price': double.tryParse(priceController.text) ?? 0.0,
                'amenities': amenitiesController.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList(),
              };

              if (room == null) {
                // Thêm mới
                await _db.collection('Room').add(data);
              } else {
                // Cập nhật
                await _db.collection('Room').doc(room.id).update(data);
              }

              if (mounted) Navigator.pop(context);
            },
            child: Text(room == null ? 'Thêm' : 'Cập nhật'),
          ),
        ],
      ),
    );
  }

  // -------------------------------
  // Giao diện danh sách phòng
  // -------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản Lý Phòng Ký Túc Xá')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showRoomDialog(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.collection('Room').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Chưa có phòng nào.'));
          }

          final rooms = snapshot.data!.docs
              .map((doc) => Room.fromFirestore(doc))
              .toList();

          return ListView.builder(
            itemCount: rooms.length, // ✅ Sửa lỗi ở đây
            itemBuilder: (context, index) {
              final room = rooms[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.meeting_room),
                  title: Text('${room.name} (${room.building})'),
                  subtitle: Text(
                    'Sức chứa: ${room.capacity} | Hiện có: ${room.currentOccupants}\n'
                    'Giá: ${room.price.toStringAsFixed(0)} VNĐ',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showRoomDialog(room: room),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteRoom(room.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
