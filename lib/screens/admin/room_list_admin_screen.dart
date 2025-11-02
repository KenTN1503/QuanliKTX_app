import 'package:flutter/material.dart';
import '../../models/room.dart';
import '../../services/firestore_service.dart';
import 'room_add_edit_screen.dart';
import 'room_detail_admin_screen.dart';

class RoomListAdminScreen extends StatelessWidget {
  final FirestoreService firestoreService = FirestoreService();

  RoomListAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Phòng KTX'),
        backgroundColor: Colors.indigo,
      ),
      body: StreamBuilder<List<Room>>(
        stream: firestoreService.getRoomsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Lỗi khi tải danh sách phòng.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final rooms = snapshot.data!;
          if (rooms.isEmpty) {
            return const Center(child: Text('Chưa có phòng nào.'));
          }

          return ListView.builder(
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.meeting_room, color: Colors.indigo),
                  title: Text('${room.name} - ${room.building}'),
                  subtitle: Text(
                    'Sức chứa: ${room.currentOccupants}/${room.capacity} | ${room.gender}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RoomAddEditScreen(room: room),
                          ),
                        );
                      } else if (value == 'delete') {
                        await firestoreService.deleteRoom(room.id);
                      } else if (value == 'view') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RoomDetailAdminScreen(room: room),
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Text('Xem chi tiết'),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Chỉnh sửa'),
                      ),
                      const PopupMenuItem(value: 'delete', child: Text('Xóa')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const RoomAddEditScreen()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
