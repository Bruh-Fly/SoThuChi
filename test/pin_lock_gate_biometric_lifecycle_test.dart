import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:local_auth/local_auth.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';
import 'package:money_checker/screens/profile_screen.dart';
import 'package:money_checker/services/biometric_auth_service.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/services/pin_security_service.dart';
import 'package:money_checker/theme/app_theme.dart';

class _CompleterBiometricClient implements BiometricAuthClient {
  Completer<bool>? pendingAuth;

  @override
  Future<bool> isDeviceSupported() async => true;

  @override
  Future<bool> canCheckBiometrics() async => true;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => const [
    BiometricType.fingerprint,
  ];

  @override
  Future<bool> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  }) {
    pendingAuth = Completer<bool>();
    return pendingAuth!.future;
  }
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('pin-gate-lifecycle-');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AccountAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    await Hive.openBox<Expense>(HiveService.boxName);
    await Hive.openBox<Account>('account_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
    await CategoryService.initialize();
    await PinSecurityService.setPin('1234');
    await BiometricAuthService.setEnabled(false);
  });

  tearDown(() {
    BiometricAuthService.resetClient();
  });

  testWidgets(
    'Tái hiện lỗi Android: bật sinh trắc học khi BiometricPrompt phát inactive/paused vẫn phải lưu BẬT và không khóa/unmount ProfileScreen',
    timeout: const Timeout(Duration(seconds: 20)),
    (tester) async {
      final fakeClient = _CompleterBiometricClient();
      BiometricAuthService.client = fakeClient;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const PinLockGate(child: ProfileScreen()),
        ),
      );
      await tester.pump();

      // Mở khóa PIN ban đầu để vào ProfileScreen
      for (final d in ['1', '2', '3', '4']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ProfileScreen), findsOneWidget);

      // Cuộn tới công tắc sinh trắc học và bật
      final bioFinder = find.text('Mở khóa bằng vân tay / khuôn mặt');
      await tester.scrollUntilVisible(bioFinder, 200);
      await tester.pump();
      expect(bioFinder, findsOneWidget);

      await tester.tap(bioFinder);
      await tester.pump();
      expect(fakeClient.pendingAuth, isNotNull);

      // Mô phỏng Android BiometricPrompt làm Activity chuyển inactive -> paused
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      // Người dùng quét vân tay ĐÚNG -> BiometricPrompt đóng -> resumed
      fakeClient.pendingAuth!.complete(true);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // KỲ VỌNG: Cờ BẬT được lưu vào Hive, không bị khóa lại về PinEntryScreen,
      // và công tắc hiển thị trạng thái BẬT (true).
      expect(BiometricAuthService.enabled, isTrue);
      expect(find.byType(PinEntryScreen), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);

      final switchTile = tester.widget<SwitchListTile>(
        find.widgetWithText(
          SwitchListTile,
          'Mở khóa bằng vân tay / khuôn mặt',
        ),
      );
      expect(switchTile.value, isTrue);

      // Khi KHÔNG đang xác thực sinh trắc học, chuyển app sang nền (paused) vẫn phải khóa lại bằng PIN
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(find.byType(PinEntryScreen), findsOneWidget);
    },
  );
}
