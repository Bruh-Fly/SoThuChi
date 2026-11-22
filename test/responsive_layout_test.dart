import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/app_routes.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/screens/add_expense_screen.dart';
import 'package:money_checker/screens/main_shell.dart';
import 'package:money_checker/screens/profile_screen.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/theme/app_theme.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('responsive-test-');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AccountAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    final box = await Hive.openBox<Expense>(HiveService.boxName);
    await Hive.openBox<Account>('account_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
    await CategoryService.initialize();

    await box.add(
      Expense(
        title: 'Ăn trưa',
        category: 'Ăn uống',
        amount: 65000,
        date: DateTime.now(),
        isIncome: false,
      ),
    );
  });

  Future<void> verifyNoLayoutErrors(
    WidgetTester tester,
    Widget screen,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final errors = <FlutterErrorDetails>[];
    final prev = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(details);
    addTearDown(() => FlutterError.onError = prev);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: screen,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      errors,
      isEmpty,
      reason: errors.map((e) => e.exceptionAsString()).join('\n'),
    );
  }

  testWidgets(
    'H-01: MainShell, ProfileScreen, AddExpenseScreen hiển thị sạch trên Tablet dọc/ngang & Phone ngang',
    timeout: const Timeout(Duration(seconds: 25)),
    (tester) async {
      // Tablet dọc (800x1280)
      await verifyNoLayoutErrors(tester, const MainShell(), const Size(800, 1280));
      // Tablet ngang (1280x800)
      await verifyNoLayoutErrors(tester, const MainShell(), const Size(1280, 800));
      // Phone xoay ngang (640x360)
      await verifyNoLayoutErrors(
        tester,
        const ProfileScreen(),
        const Size(640, 360),
      );
      await verifyNoLayoutErrors(
        tester,
        const AddExpenseScreen(),
        const Size(640, 360),
      );
    },
  );
}
