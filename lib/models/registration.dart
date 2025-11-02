import 'package:cloud_firestore/cloud_firestore.dart';

class Registration {
  final String id;
  final String roomId;
  final String roomName;
  final String userId;
  final String userEmail;
  final Timestamp registeredAt;
  final String status;

  Registration({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.userId,
    required this.userEmail,
    required this.registeredAt,
    required this.status,
  });

  factory Registration.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Registration(
      id: doc.id,
      roomId: data['roomId'] as String? ?? '',
      roomName: data['roomName'] as String? ?? '',
      userId: data['userId'] as String? ?? '',
      userEmail: data['userEmail'] as String? ?? '',
      registeredAt: data['registeredAt'] as Timestamp? ?? Timestamp(0, 0),
      status: data['status'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'roomId': roomId,
      'roomName': roomName,
      'userId': userId,
      'userEmail': userEmail,
      'registeredAt': registeredAt,
      'status': status,
    };
  }
}
