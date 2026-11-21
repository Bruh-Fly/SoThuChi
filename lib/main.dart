import 'package:flutter/material.dart';
import 'package:money_checker/app_routes.dart';
import 'package:money_checker/screens/main_shell.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo Hive, đăng ký adapter và mở các box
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
        ),
        useMaterial3: true,
      ),
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: const PinLockGate(child: MainShell()),
    );
  }
}
