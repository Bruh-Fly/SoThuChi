import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/app_routes.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/screens/main_shell.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/hive_service.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp('home-flow-test-');
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AccountAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    await Hive.openBox<Expense>(HiveService.boxName);
    await Hive.openBox<Account>('account_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
    await CategoryService.initialize();
  });

  Future<void> flushHive(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets(
    'Luồng đầy đủ: MainShell + Thêm -> Sửa -> Xóa giao dịch + đổi tab giữ state',
    timeout: const Timeout(Duration(seconds: 25)),
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: MainShell(),
        ),
      );
      await tester.pump();

      // 1. Trạng thái ban đầu trống ở tab Trang chủ (index 0)
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      expect(find.text('Chưa có chi tiêu nào trong tháng này'), findsOneWidget);

      // 2. THÊM giao dịch 50.000 ₫ qua FAB -> AddExpenseScreen mở ngoài MainShell (không có NavigationBar)
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(NavigationBar), findsNothing);

      final firstCategoryName = CategoryService.ofType(false).first.name;
      await tester.tap(find.text(firstCategoryName));
      await tester.pump();

      await tester.tap(find.text('5'));
      await tester.pump();
      await tester.tap(find.text('0'));
      await tester.pump();
      await tester.tap(find.text('000'));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.check).last);
      await flushHive(tester);

      expect(HiveService.getBox().length, 1);
      expect(HiveService.getBox().values.single.amount, 50000);
      expect(find.text(firstCategoryName), findsOneWidget);
      expect(find.text('-50.000 ₫'), findsWidgets);

      // 3. Kiểm tra đổi tab trên MainShell giữ state và đúng selectedIndex
      await tester.tap(find.text('Báo cáo'));
      await tester.pump();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      await tester.tap(find.text('Tôi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        3,
      );
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.text('Trang chủ'));
      await tester.pump();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      expect(find.text('-50.000 ₫'), findsWidgets);

      // 4. SỬA giao dịch thành 75.000 ₫
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('C'));
      await tester.pump();
      await tester.tap(find.text('7'));
      await tester.pump();
      await tester.tap(find.text('5'));
      await tester.pump();
      await tester.tap(find.text('000'));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.check).last);
      await flushHive(tester);

      expect(HiveService.getBox().length, 1);
      expect(HiveService.getBox().values.single.amount, 75000);
      expect(find.text('-75.000 ₫'), findsWidgets);

      // 5. XÓA giao dịch có xác nhận -> quay lại trạng thái trống
      await tester.tap(find.byIcon(Icons.delete));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Xóa'));
      await flushHive(tester);

      expect(HiveService.getBox().isEmpty, isTrue);
      expect(find.text('Chưa có chi tiêu nào trong tháng này'), findsOneWidget);
    },
  );
}
