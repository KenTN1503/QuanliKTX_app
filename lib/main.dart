import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Services & Models
import './services/auth_service.dart';
import './services/firestore_service.dart';
import './models/student.dart';

// Screens
import './screens/home_screen.dart';
import './screens/login_screen.dart';
import './screens/admin/admin_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const KTXApp());

  // ✅ Cấu hình EasyLoading
  configLoading();
}

void configLoading() {
  EasyLoading.instance
    ..indicatorType = EasyLoadingIndicatorType.circle
    ..loadingStyle = EasyLoadingStyle.dark
    ..maskColor = Colors.black.withOpacity(0.3)
    ..userInteractions = false;
}

class KTXApp extends StatelessWidget {
  const KTXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => AuthService()),
        Provider(create: (ctx) => FirestoreService()),
      ],
      child: MaterialApp(
        title: 'Quản lý KTX',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          fontFamily: 'Lato',
        ),
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),

        // ✅ Tích hợp EasyLoading
        builder: EasyLoading.init(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final firestoreService = Provider.of<FirestoreService>(context);

    if (authService.isLoggedIn && authService.user != null) {
      return FutureBuilder<Student?>(
        future: firestoreService.getStudentProfile(authService.user!.uid),
        builder: (context, snapshot) {
          // ✅ Thêm hiệu ứng Flutter Animate cho loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(
                child: const CircularProgressIndicator()
                    .animate()
                    .scale(duration: 500.ms)
                    .fadeIn(),
              ),
            );
          }

          if (snapshot.hasError) {
            return HomeScreen();
          }

          if (snapshot.connectionState == ConnectionState.done) {
            final studentProfile = snapshot.data;
            if (studentProfile != null && studentProfile.role == 'admin') {
              return const AdminHomeScreen();
            } else {
              return HomeScreen();
            }
          }

          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      );
    } else {
      return const LoginScreen();
    }
  }
}
