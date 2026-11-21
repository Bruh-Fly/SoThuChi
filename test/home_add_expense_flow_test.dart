import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/screens/home_screen.dart';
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
    'Luồng đầy đủ: Thêm -> Sửa -> Xóa giao dịch giữa Home và AddExpense',
    timeout: const Timeout(Duration(seconds: 20)),
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
      await tester.pump();

      // 1. Trạng thái ban đầu trống
      expect(find.text('Chưa có chi tiêu nào trong tháng này'), findsOneWidget);

      // 2. THÊM giao dịch 50.000 ₫ qua FAB -> AddExpenseScreen
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final firstCategoryName = CategoryService.ofType(false).first.name;
      await tester.tap(find.text(firstCategoryName));
      await tester.pump();

      await tester.tap(find.text('5'));
      await tester.pump();
      await tester.tap(find.text('0'));
      await tester.pump();
      await tester.tap(find.text('000'));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.check));
      await flushHive(tester);

      expect(HiveService.getBox().length, 1);
      expect(HiveService.getBox().values.single.amount, 50000);
      expect(find.text(firstCategoryName), findsOneWidget);
      expect(find.text('-50.000 ₫'), findsWidgets);

      // 3. SỬA giao dịch thành 75.000 ₫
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

      await tester.tap(find.byIcon(Icons.check));
      await flushHive(tester);

      expect(HiveService.getBox().length, 1);
      expect(HiveService.getBox().values.single.amount, 75000);
      expect(find.text('-75.000 ₫'), findsWidgets);

      // 4. XÓA giao dịch có xác nhận -> quay lại trạng thái trống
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
