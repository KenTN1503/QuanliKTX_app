import 'package:cloud_firestore/cloud_firestore.dart';

class Room {
  final String id;
  final String name;
  final String building;
  final int capacity;
  final int currentOccupants;
  final String gender;
  final double price;
  final List<String> amenities;
  final String? imageUrl;
  final String? assetImagePath;

  Room({
    required this.id,
    required this.name,
    required this.building,
    required this.capacity,
    required this.currentOccupants,
    required this.gender,
    required this.price,
    this.amenities = const [],
    this.imageUrl,
    this.assetImagePath,
  });

  int get availableSlots => capacity - currentOccupants;
  bool get isAvailable => availableSlots > 0;

  factory Room.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    print('Converting Firestore document to Room:');
    print('Document ID: ${doc.id}');
    print('Raw data: $data');

    final room = Room(
      id: doc.id,
      name: data['name'] ?? 'Không có tên',
      building: data['building'] ?? 'N/A',
      capacity: data['capacity'] ?? 0,
      currentOccupants: data['currentOccupants'] ?? 0,
      gender: data['gender'] ?? 'N/A',
      price: (data['price'] ?? 0).toDouble(),
      amenities: data['amenities'] != null
          ? List<String>.from(data['amenities'])
          : [],
      imageUrl: data['imageUrl'] as String?,
      assetImagePath: data['assetImagePath'] as String?,
    );

    print('Converted Room object: $room');
    return room;
  }

  @override
  String toString() {
    return 'Room{id: $id, name: $name, building: $building, capacity: $capacity, currentOccupants: $currentOccupants, gender: $gender, price: $price}';
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'building': building,
    'capacity': capacity,
    'currentOccupants': currentOccupants,
    'gender': gender,
    'price': price,
    'amenities': amenities,
    'imageUrl': imageUrl,
    'assetImagePath': assetImagePath,
  };
}
