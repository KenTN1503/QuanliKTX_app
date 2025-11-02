import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String uid;
  final String email;
  final String? fullName;
  final String? studentId;
  final String? phoneNumber;
  final String? faculty;
  final String? gender;
  final String role;
  final Timestamp? createdAt;

  Student({
    required this.uid,
    required this.email,
    this.fullName,
    this.studentId,
    this.phoneNumber,
    this.faculty,
    this.gender,
    this.role = 'student',
    this.createdAt,
  });

  factory Student.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Student(
      uid: doc.id,
      // SỬA LỖI: Đảm bảo đọc được 'email' hoặc 'email1' (từ Firebase của bạn)
      email: data['email1'] ?? data['email'] ?? '',
      fullName: data['fullName'],
      studentId: data['studentId'],
      phoneNumber: data['phoneNumber'],
      faculty: data['faculty'],
      gender: data['gender'],
      role: data['role'] ?? 'student',
      createdAt: data['createdAt'],
    );
  }

  Map<String, dynamic> toMap() => {
    'email': email,
    'fullName': fullName,
    'studentId': studentId,
    'phoneNumber': phoneNumber,
    'faculty': faculty,
    'gender': gender,
    'role': role,
    'createdAt': createdAt ?? Timestamp.now(),
  };
}
