import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/room.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegistrationScreen extends StatefulWidget {
  // THAY ĐỔI 1: Cho phép 'room' có thể là null và không bắt buộc
  final Room? room;
  const RegistrationScreen({super.key, this.room});

  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers giữ nguyên
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _facultyController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedGender = 'Nam';

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    final authService = Provider.of<AuthService>(context, listen: false);
    final firestoreService = FirestoreService();

    try {
      // 2. Tạo tài khoản người dùng
      final userCredential = await authService.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (userCredential?.user != null) {
        final user = userCredential!.user!;

        // 3. Chuẩn bị dữ liệu sinh viên
        final studentData = {
          'uid': user.uid,
          'email': user.email!,
          'fullName': _fullNameController.text.trim(),
          'studentId': _studentIdController.text.trim(),
          'faculty': _facultyController.text.trim(),
          'phoneNumber': _phoneController.text.trim(),
          'gender': _selectedGender,
        };

        // 4. Lưu thông tin sinh viên vào collection 'students' (chỉ gọi 1 lần qua service)
        await firestoreService.createStudentProfile(user.uid, studentData);

        // THAY ĐỔI 2: Chỉ tạo yêu cầu đăng ký phòng NẾU có thông tin phòng
        if (widget.room != null) {
          await firestoreService.registerUserForRoom(
            roomId: widget.room!.id,
            roomName: widget.room!.name,
            userId: user.uid,
            userEmail: user.email!,
          );
        }

        // 6. Thông báo thành công và quay về màn hình chính
        if (mounted) {
          final successMessage = widget.room != null
              ? 'Đăng ký tài khoản và phòng thành công!'
              : 'Đăng ký tài khoản thành công!';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(successMessage),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String errorMessage = 'Đã có lỗi xảy ra.';
        if (e.code == 'email-already-in-use') {
          errorMessage = 'Email này đã được sử dụng.';
        } else if (e.code == 'weak-password') {
          errorMessage = 'Mật khẩu quá yếu.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // THAY ĐỔI 3: Tạo tiêu đề và nút bấm động tùy thuộc vào việc có phòng hay không
    final isRegisteringForRoom = widget.room != null;
    final appBarTitle = isRegisteringForRoom
        ? 'Đăng ký phòng ${widget.room!.name}'
        : 'Tạo tài khoản';
    final buttonText = isRegisteringForRoom ? 'Hoàn tất đăng ký' : 'Đăng ký';

    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Thông tin tài khoản',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email sinh viên'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập email' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Mật khẩu'),
                obscureText: true,
                validator: (v) =>
                    v!.length < 6 ? 'Mật khẩu cần ít nhất 6 ký tự' : null,
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Thông tin cá nhân',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Họ và tên'),
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập họ tên' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _studentIdController,
                decoration: const InputDecoration(labelText: 'Mã số sinh viên'),
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập MSSV' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _facultyController,
                decoration: const InputDecoration(
                  labelText: 'Khoa / Ngành học',
                ),
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập Khoa' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedGender,
                decoration: const InputDecoration(labelText: 'Giới tính'),
                items: const [
                  DropdownMenuItem(value: 'Nam', child: Text('Nam')),
                  DropdownMenuItem(value: 'Nữ', child: Text('Nữ')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedGender = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập SĐT' : null,
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(buttonText),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
