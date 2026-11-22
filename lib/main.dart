import 'package:flutter/material.dart';
import 'package:money_checker/app_routes.dart';
import 'package:money_checker/screens/main_shell.dart';
import 'package:money_checker/screens/onboarding_screen.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/services/theme_service.dart';
import 'package:money_checker/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService.init();
  await CategoryService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeService.listenable,
      builder: (context, _, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Money Checker',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeService.themeMode,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const PinLockGate(child: OnboardingGate(child: MainShell())),
      ),
    );
  }
}
