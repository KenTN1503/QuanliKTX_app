import 'package:flutter/material.dart';
import '../../models/room.dart';
import '../../services/firestore_service.dart';

class RoomAddEditScreen extends StatefulWidget {
  final Room? room;

  const RoomAddEditScreen({super.key, this.room});

  @override
  State<RoomAddEditScreen> createState() => _RoomAddEditScreenState();
}

class _RoomAddEditScreenState extends State<RoomAddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  late TextEditingController nameController;
  late TextEditingController buildingController;
  late TextEditingController capacityController;
  late TextEditingController occupantsController;
  late TextEditingController genderController;
  late TextEditingController priceController;
  late TextEditingController amenitiesController;
  late TextEditingController imageUrlController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.room?.name ?? '');
    buildingController = TextEditingController(
      text: widget.room?.building ?? '',
    );
    capacityController = TextEditingController(
      text: widget.room?.capacity.toString() ?? '',
    );
    occupantsController = TextEditingController(
      text: widget.room?.currentOccupants.toString() ?? '',
    );
    genderController = TextEditingController(text: widget.room?.gender ?? '');
    priceController = TextEditingController(
      text: widget.room?.price.toString() ?? '',
    );
    amenitiesController = TextEditingController(
      text: widget.room?.amenities.join(', ') ?? '',
    );
    imageUrlController = TextEditingController(
      text: widget.room?.imageUrl ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    buildingController.dispose();
    capacityController.dispose();
    occupantsController.dispose();
    genderController.dispose();
    priceController.dispose();
    amenitiesController.dispose();
    imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveRoom() async {
    if (!_formKey.currentState!.validate()) return;

    final room = Room(
      id: widget.room?.id ?? '',
      name: nameController.text.trim(),
      building: buildingController.text.trim(),
      capacity: int.tryParse(capacityController.text.trim()) ?? 0,
      currentOccupants: int.tryParse(occupantsController.text.trim()) ?? 0,
      gender: genderController.text.trim(),
      price: double.tryParse(priceController.text.trim()) ?? 0,
      amenities: amenitiesController.text
          .split(',')
          .map((e) => e.trim())
          .toList(),
      imageUrl: imageUrlController.text.trim().isEmpty
          ? null
          : imageUrlController.text.trim(),
    );

    if (widget.room == null) {
      await _firestoreService.addRoom(room);
    } else {
      await _firestoreService.updateRoom(widget.room!.id, room);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.room == null ? 'Thêm Phòng' : 'Chỉnh sửa Phòng'),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextField(nameController, 'Tên phòng'),
              _buildTextField(buildingController, 'Tòa nhà'),
              _buildTextField(
                capacityController,
                'Sức chứa',
                type: TextInputType.number,
              ),
              _buildTextField(
                occupantsController,
                'Số người hiện tại',
                type: TextInputType.number,
              ),
              _buildTextField(genderController, 'Giới tính (Nam/Nữ)'),
              _buildTextField(
                priceController,
                'Giá thuê (VNĐ)',
                type: TextInputType.number,
              ),
              _buildTextField(
                amenitiesController,
                'Tiện ích (cách nhau bởi dấu phẩy)',
              ),
              _buildTextField(imageUrlController, 'Link ảnh (tùy chọn)'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveRoom,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                child: const Text('Lưu', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) =>
            (value == null || value.isEmpty) ? 'Không được để trống' : null,
      ),
    );
  }
}
