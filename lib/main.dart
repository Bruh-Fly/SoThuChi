import 'package:flutter/material.dart';
import 'package:money_checker/screens/home_screen.dart';
import 'package:money_checker/services/hive_service.dart'; // Import cái này vào
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Gọi duy nhất dòng này để khởi tạo, đăng ký adapter và mở box
  await HiveService.init();
  await CategoryService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Money Checker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.yellow,
        ), // Đổi cho hợp tone màu vàng
        useMaterial3: true,
      ),
      home: PinLockGate(child: HomeScreen()),
    );
  }
}
