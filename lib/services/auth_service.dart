import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firestore_service.dart'; // Cần thiết để tạo hồ sơ khi đăng nhập bằng Google

class AuthService with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        '914413627481-dfgbfnerjuqdtf3sil6d498fe0sbt3pd.apps.googleusercontent.com',
  );
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoggedIn = false;
  User? _user;
  String? _role;

  bool get isLoggedIn => _isLoggedIn;
  User? get user => _user;
  String? get userRole => _role;

  AuthService() {
    _auth.authStateChanges().listen((User? user) {
      // --- SỬA LỖI (Thêm 1) ---
      // Lưu lại trạng thái cũ
      final bool oldLoginState = _isLoggedIn;
      // --- KẾT THÚC SỬA LỖI (Thêm 1) ---

      if (user == null) {
        _isLoggedIn = false;
        _user = null;
      } else {
        _isLoggedIn = true;
        _user = user;
      }

      // --- SỬA LỖI (Thêm 2) ---
      // Chỉ thông báo nếu trạng thái thực sự thay đổi
      // Điều này ngăn chặn lỗi "race condition" (2 thông báo)
      if (_isLoggedIn != oldLoginState) {
        notifyListeners();
      }
      // --- KẾT THÚC SỬA LỖI (Thêm 2) ---
    });
  }

  /// **1. Đăng nhập bằng Email và Mật khẩu**
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _user = userCredential.user;
      _isLoggedIn = true;

      // Kiểm tra role của user từ Firestore
      final studentProfile = await _firestoreService.getStudentProfile(
        _user!.uid,
      );
      if (studentProfile != null) {
        _role = studentProfile.role;
      }

      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'wrong-password') {
        return 'Email hoặc mật khẩu không chính xác.';
      }
      return 'Đã có lỗi xảy ra. Vui lòng thử lại.';
    }
  }

  /// **2. Đăng ký bằng Email và Mật khẩu**
  Future<UserCredential?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // --- SỬA LỖI (Thêm 4) ---
      // Phải thông báo thủ công
      _user = userCredential.user;
      _isLoggedIn = true;
      notifyListeners();
      // --- KẾT THÚC SỬA LỖI (Thêm 4) ---

      return userCredential;
    } on FirebaseAuthException {
      rethrow; // Ném lỗi ra ngoài để UI xử lý
    }
  }

  /// **3. Đăng nhập bằng Google**
  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;

      if (user != null) {
        final studentProfile = await _firestoreService.getStudentProfile(
          user.uid,
        );
        if (studentProfile == null) {
          final newStudentData = {
            'uid': user.uid,
            'email': user.email!,
            'fullName': user.displayName,
            'studentId': null,
            'faculty': null,
            'phoneNumber': null,
            'gender': null,
            'role': 'student',
          };
          await _firestoreService.createStudentProfile(
            user.uid,
            newStudentData,
          );
        }

        _user = user;
        _isLoggedIn = true;

        // Lấy role từ profile
        if (studentProfile != null) {
          _role = studentProfile.role;
        }

        notifyListeners();
      }
    } catch (e) {
      // Rethrow để UI có thể bắt và hiển thị thông báo lỗi
      rethrow;
    }
  }

  /// **4. Đăng nhập với tư cách khách (Ẩn danh)**

  /// **5. Đăng xuất**
  Future<void> signOut() async {
    if (await _googleSignIn.isSignedIn()) {
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
    // Listener authStateChanges sẽ tự động xử lý
  }
}
