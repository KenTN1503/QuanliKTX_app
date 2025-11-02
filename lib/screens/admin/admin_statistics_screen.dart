import 'package:flutter/material.dart';
import 'package:quanlidatphongktx_androi/models/registration.dart';
import 'package:quanlidatphongktx_androi/models/room.dart';
import 'package:quanlidatphongktx_androi/services/firestore_service.dart';
import 'package:quanlidatphongktx_androi/widgets/stat_card.dart';

class AdminStatisticsScreen extends StatefulWidget {
  const AdminStatisticsScreen({super.key});

  @override
  State<AdminStatisticsScreen> createState() => _AdminStatisticsScreenState();
}

class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<Map<String, dynamic>> _statsFuture;

  // Hàm này sẽ gọi cả 2 hàm Future cùng lúc
  Future<Map<String, dynamic>> _loadStats() async {
    try {
      // Chạy cả 2 yêu cầu lấy dữ liệu cùng một lúc
      final results = await Future.wait([
        _firestoreService.getAllRoomsOnce(),
        _firestoreService.getAllApprovedRegistrations(),
      ]);

      final List<Room> allRooms = results[0] as List<Room>;
      final List<Registration> allApprovedRegs =
          results[1] as List<Registration>;

      // --- BẮT ĐẦU TÍNH TOÁN ---

      // 1. Tổng số sinh viên = số đơn được duyệt
      final int totalStudents = allApprovedRegs.length;

      // 2. Tổng sức chứa = sức chứa của tất cả các phòng cộng lại
      final int totalCapacity = allRooms.fold(
        0,
        (sum, room) => sum + room.capacity,
      );

      // 3. Tỷ lệ lấp đầy
      final double occupancyRate = totalCapacity == 0
          ? 0
          : (totalStudents / totalCapacity);

      // 4. Đếm số sinh viên trong từng phòng
      //    (Chúng ta phải tự đếm vì trường 'currentOccupants' trong 'rooms'
      //    có thể không được cập nhật tự động)
      final Map<String, int> occupantsPerRoom = {};
      for (var reg in allApprovedRegs) {
        occupantsPerRoom[reg.roomId] = (occupantsPerRoom[reg.roomId] ?? 0) + 1;
      }

      // 5. Đếm số phòng trống / phòng đầy
      int availableRooms = 0;
      int fullRooms = 0;
      for (var room in allRooms) {
        int currentOccupants = occupantsPerRoom[room.id] ?? 0;
        if (currentOccupants < room.capacity) {
          availableRooms++;
        } else {
          fullRooms++;
        }
      }

      return {
        'totalStudents': totalStudents,
        'totalCapacity': totalCapacity,
        'occupancyRate': occupancyRate,
        'availableRooms': availableRooms,
        'fullRooms': fullRooms,
        'totalRooms': allRooms.length,
      };
    } catch (e) {
      // Ném lỗi ra ngoài để FutureBuilder có thể bắt
      rethrow;
    }
  }

  @override
  void initState() {
    super.initState();
    // Gọi hàm load stats khi màn hình được build
    _statsFuture = _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thống Kê')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _statsFuture,
        builder: (context, snapshot) {
          // Trường hợp đang tải
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Trường hợp có lỗi
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Lỗi tải thống kê: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          // Trường hợp có dữ liệu
          if (snapshot.hasData) {
            final stats = snapshot.data!;
            final String occupancyPercent =
                '${(stats['occupancyRate'] * 100).toStringAsFixed(1)}%';

            return GridView.count(
              crossAxisCount: 2, // 2 cột
              padding: const EdgeInsets.all(16),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                StatCard(
                  title: 'Sinh viên đang ở',
                  value: stats['totalStudents'].toString(),
                  icon: Icons.people,
                  color: Colors.blue,
                ),
                StatCard(
                  title: 'Tỷ lệ lấp đầy',
                  value: occupancyPercent,
                  icon: Icons.pie_chart,
                  color: Colors.green,
                ),
                StatCard(
                  title: 'Phòng còn trống',
                  value: stats['availableRooms'].toString(),
                  icon: Icons.bed,
                  color: Colors.orange,
                ),
                StatCard(
                  title: 'Tổng sức chứa',
                  value:
                      '${stats['totalStudents']} / ${stats['totalCapacity']}',
                  icon: Icons.groups,
                  color: Colors.purple,
                ),
              ],
            );
          }

          // Mặc định
          return const Center(child: Text('Không có dữ liệu.'));
        },
      ),
      // Nút tải lại dữ liệu
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _statsFuture = _loadStats();
          });
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
