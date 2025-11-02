import 'package'
    ':flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/room.dart';
import '../models/student.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import './registration_screen.dart';
import './edit_profile_screen.dart';

class RoomDetailScreen extends StatefulWidget {
  final Room room;

  const RoomDetailScreen({super.key, required this.room});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  bool _isLoading = false;

  // --- HÀM XỬ LÝ ĐĂNG KÝ ---
  Future<void> _handleRegistration() async {
    // Dòng này cần 'context' và phải nằm trong hàm build hoặc
    // một hàm được gọi từ build. Đảm bảo 'context' có thể truy cập được.
    if (!context.mounted) return;

    final authService = Provider.of<AuthService>(context, listen: false);

    if (!authService.isLoggedIn) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => RegistrationScreen(room: widget.room),
        ),
      );
      return;
    }

    final user = authService.user;
    if (user == null) {
      // Xử lý trường hợp user null (mặc dù isLoggedIn là true)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy thông tin người dùng.')),
      );
      return;
    }

    if (user.isAnonymous) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Để đăng ký, vui lòng tạo một tài khoản đầy đủ.'),
          backgroundColor: Colors.blue,
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => RegistrationScreen(room: widget.room),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);

    try {
      final firestoreService = FirestoreService(); // Khởi tạo service

      final existingRegistration = await firestoreService.getUserRegistration(
        user.uid,
      );
      if (existingRegistration != null) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Bạn đã có một đơn đăng ký ở phòng ${existingRegistration.roomName}.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
        return; // Dừng hàm
      }

      final studentProfile = await firestoreService.getStudentProfile(user.uid);

      // Kiểm tra thông tin cơ bản
      if (studentProfile == null ||
          studentProfile.fullName == null ||
          studentProfile.fullName!.isEmpty ||
          studentProfile.studentId == null ||
          studentProfile.studentId!.isEmpty ||
          studentProfile.gender == null ||
          studentProfile.gender!.isEmpty) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Vui lòng cập nhật đầy đủ thông tin cá nhân (bao gồm giới tính) trước khi đăng ký.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => EditProfileScreen(
              student:
                  studentProfile ??
                  Student(uid: user.uid, email: user.email!, role: 'student'),
            ),
          ),
        );
        return;
      }

      // Kiểm tra giới tính phù hợp với phòng
      if (widget.room.gender != studentProfile.gender) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Phòng ${widget.room.name} chỉ dành cho ${widget.room.gender}.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      await firestoreService.registerUserForRoom(
        roomId: widget.room.id,
        roomName: widget.room.name,
        userId: user.uid,
        userEmail: user.email!,
      );

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã gửi yêu cầu đăng ký phòng ${widget.room.name} thành công!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Đã có lỗi xảy ra: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- GIAO DIỆN ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.room.name),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    onError: (exception, stackTrace) {
                      // Removed print statement for production
                    },
                    image:
                        (widget.room.assetImagePath != null &&
                            widget.room.assetImagePath!.isNotEmpty)
                        ? AssetImage(widget.room.assetImagePath!)
                        : (widget.room.imageUrl != null &&
                              widget.room.imageUrl!.isNotEmpty)
                        ? NetworkImage(widget.room.imageUrl!)
                        : const NetworkImage(
                                'https://placehold.co/600x400/e0e7ff/4338ca?text=Ph%C3%B2ng+KTX',
                              )
                              as ImageProvider,
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                    child: Text(
                      '${widget.room.name} - ${widget.room.building}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildInfoSection('Thông tin cơ bản', [
                _buildInfoRow(
                  Icons.people_alt_outlined,
                  'Sức chứa',
                  '${widget.room.currentOccupants} / ${widget.room.capacity} người',
                ),
                _buildInfoRow(
                  widget.room.gender == 'Nam' ? Icons.male : Icons.female,
                  'Đối tượng',
                  'Phòng ${widget.room.gender}',
                ),
                _buildInfoRow(
                  Icons.attach_money,
                  'Chi phí',
                  '${widget.room.price.toStringAsFixed(0)} VNĐ/tháng',
                ),
              ]),
              const SizedBox(height: 24),
              _buildInfoSection('Tiện ích trong phòng', [
                for (var amenity in widget.room.amenities)
                  _buildInfoRow(Icons.check_circle_outline, amenity, ''),
                if (widget.room.amenities.isEmpty)
                  _buildInfoRow(
                    Icons.info_outline,
                    'Chưa cập nhật tiện ích',
                    '',
                  ),
              ]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton.icon(
                icon: const Icon(Icons.app_registration),
                label: const Text('Đăng ký ngay'),
                onPressed: widget.room.isAvailable ? _handleRegistration : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: widget.room.isAvailable
                      ? Colors.indigo
                      : Colors.grey,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ),
    );
  }

  // --- CÁC HÀM HELPER ĐÃ ĐƯỢC ĐIỀN ĐẦY ĐỦ ---

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
          color: Colors.grey.shade100,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigo, size: 20),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 16)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
