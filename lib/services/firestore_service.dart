import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room.dart';
import '../models/registration.dart';
import '../models/student.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Chức năng quản lý Phòng ---
  Stream<List<Room>> getRoomsStream() {
    // Hàm này dùng cho cả Student và Admin
    return _db.collection('Room').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();
    });
  }

  // --- Chức năng quản lý Sinh viên (Student) ---

  /// Tạo hồ sơ sinh viên mới trong collection 'students'
  Future<void> createStudentProfile(
    String uid,
    Map<String, dynamic> studentData,
  ) async {
    try {
      // SỬA LỖI: Tự động gán vai trò 'student' nếu chưa có
      studentData['role'] = studentData['role'] ?? 'student';

      // Dùng set() để tạo mới document với ID là uid của user
      await _db.collection('students').doc(uid).set(studentData);
    } catch (e) {
      // Removed print statement for production
      rethrow; // Ném lỗi ra ngoài để UI có thể xử lý
    }
  }

  /// Lấy thông tin hồ sơ của một sinh viên và chuyển thành đối tượng Student
  Future<Student?> getStudentProfile(String uid) async {
    try {
      final docSnapshot = await _db.collection('students').doc(uid).get();
      if (docSnapshot.exists) {
        return Student.fromFirestore(docSnapshot);
      }
      return null;
    } catch (e) {
      // Removed print statement for production
      return null;
    }
  }

  /// Cập nhật thông tin hồ sơ của một sinh viên đã tồn tại
  Future<void> updateStudentProfile(
    String uid,
    Map<String, dynamic> data,
  ) async {
    try {
      await _db.collection('students').doc(uid).update(data);
    } catch (e) {
      // Removed print statement for production
      rethrow; // Ném lỗi ra ngoài để UI xử lý
    }
  }

  // --- Chức năng quản lý Đăng ký phòng ---

  /// Tạo một yêu cầu đăng ký phòng mới và cập nhật số slot
  Future<void> registerUserForRoom({
    required String roomId,
    required String roomName,
    required String userId,
    required String userEmail,
  }) async {
    try {
      // Thực hiện trong một transaction để đảm bảo tính nhất quán
      await _db.runTransaction((transaction) async {
        // 1. Kiểm tra xem phòng còn slot không
        final roomDoc = await transaction.get(
          _db.collection('Room').doc(roomId),
        );
        if (!roomDoc.exists) {
          throw Exception('Phòng không tồn tại');
        }

        final roomData = roomDoc.data() as Map<String, dynamic>;
        final currentOccupants = roomData['currentOccupants'] as int? ?? 0;
        final capacity = roomData['capacity'] as int? ?? 0;

        // Kiểm tra xem còn chỗ không
        if (currentOccupants >= capacity) {
          throw Exception('Phòng đã hết chỗ');
        }

        // 2. Tạo đăng ký mới
        final registrationRef = _db.collection('registrations').doc();
        transaction.set(registrationRef, {
          'roomId': roomId,
          'roomName': roomName,
          'userId': userId,
          'userEmail': userEmail,
          'registeredAt': Timestamp.now(),
          'status': 'pending',
        });

        // 3. Cập nhật số lượng chỗ đã đăng ký trong phòng
        transaction.update(_db.collection('Room').doc(roomId), {
          'currentOccupants': currentOccupants + 1,
        });
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Lấy thông tin đơn đăng ký của một sinh viên (lấy 1 đơn)
  Future<Registration?> getUserRegistration(String userId) async {
    try {
      final querySnapshot = await _db
          .collection('registrations')
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return null;
      }
      return Registration.fromFirestore(querySnapshot.docs.first);
    } catch (e) {
      // Removed print statement for production
      return null;
    }
  }

  /// Lấy MỘT DANH SÁCH các đơn đăng ký của sinh viên (theo thời gian thực)
  Stream<List<Registration>> getRegistrationsStream(String userId) {
    return _db
        .collection('registrations')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Registration.fromFirestore(doc))
              .toList(),
        );
  }

  // --- CHỨC NĂNG CỦA ADMIN (Đã thêm) ---

  /// [Admin] Lấy TẤT CẢ đơn đăng ký theo trạng thái (ví dụ: 'pending')
  Stream<List<Registration>> getRegistrationsByStatus(String status) {
    return _db
        .collection('registrations')
        .where('status', isEqualTo: status)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Registration.fromFirestore(doc))
              .toList(),
        );
  }

  /// [Admin] Cập nhật trạng thái của một đơn đăng ký
  Future<void> updateRegistrationStatus(String regId, String newStatus) async {
    try {
      // Giữ nguyên tên 'regId' để khớp với 'admin_request_card.dart'
      await _db.collection('registrations').doc(regId).update({
        'status': newStatus,
      });
    } catch (e) {
      rethrow;
    }
  }

  // --- CÁC HÀM CHO TRANG THỐNG KÊ (Đã giữ lại) ---

  /// [Admin] Lấy TẤT CẢ các phòng (chỉ 1 lần)
  Future<List<Room>> getAllRoomsOnce() async {
    try {
      final snapshot = await _db.collection('Room').get();
      return snapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// [Admin] Lấy TẤT CẢ các đơn đăng ký ĐÃ ĐƯỢC DUYỆT (chỉ 1 lần)
  Future<List<Registration>> getAllApprovedRegistrations() async {
    try {
      final snapshot = await _db
          .collection('registrations')
          .where('status', isEqualTo: 'approved')
          .get();
      return snapshot.docs
          .map((doc) => Registration.fromFirestore(doc))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // --- CÁC HÀM QUẢN LÝ PHÒNG MỚI (Đã thêm) ---

  /// (Admin) Thêm phòng mới
  Future<void> addRoom(Room room) async {
    // Chuyển đổi Room object thành Map để lưu
    await _db.collection('rooms').add(room.toMap());
  }

  /// (Admin) Cập nhật thông tin phòng
  Future<void> updateRoom(String roomId, Room updatedRoom) async {
    // Chuyển đổi Room object thành Map để cập nhật
    await _db.collection('rooms').doc(roomId).update(updatedRoom.toMap());
  }

  /// (Admin) Xóa phòng
  Future<void> deleteRoom(String roomId) async {
    await _db.collection('rooms').doc(roomId).delete();
  }
}
