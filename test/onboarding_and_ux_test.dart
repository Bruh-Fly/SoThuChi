import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/app_routes.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/screens/add_expense_screen.dart';
import 'package:money_checker/screens/home_screen.dart';
import 'package:money_checker/screens/onboarding_screen.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/services/onboarding_service.dart';
import 'package:money_checker/theme/app_theme.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('onboarding-ux-test-');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AccountAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    await Hive.openBox<Expense>(HiveService.boxName);
    await Hive.openBox<Account>('account_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
    await CategoryService.initialize();
  });

  testWidgets(
    'E-03 & E-01: Onboarding chọn tiền tệ, EmptyState CTA và inline validation AddExpense',
    timeout: const Timeout(Duration(seconds: 25)),
    (tester) async {
      expect(OnboardingService.shouldShow, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: const OnboardingGate(child: HomeScreen()),
        ),
      );
      await tester.pump();

      // Trang 1 -> Tiếp tục sang Trang 2 (Chọn tiền tệ)
      expect(find.text('Quản lý thu chi đơn giản'), findsOneWidget);
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Chọn USD ở trang 2
      expect(find.text('Chọn tiền tệ chính'), findsOneWidget);
      await tester.tap(find.text('USD (\$)'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(CurrencyService.primaryCurrency, 'USD');

      // Tiếp tục sang Trang 3 -> Bắt đầu ngay
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Bắt đầu ngay'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(OnboardingService.shouldShow, isFalse);

      // HomeScreen hiển thị EmptyState có nút CTA -> mở AddExpenseScreen
      expect(find.text('Thêm giao dịch đầu tiên'), findsOneWidget);
      await tester.tap(find.text('Thêm giao dịch đầu tiên'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(AddExpenseScreen), findsOneWidget);

      // E-01: Bấm nút lưu khi chưa chọn danh mục -> báo lỗi inline tại chỗ
      await tester.tap(find.byTooltip('Lưu giao dịch'));
      await tester.pump();
      expect(find.text('Vui lòng chọn danh mục.'), findsOneWidget);

      // Chọn danh mục nhưng chưa nhập tiền -> báo lỗi số tiền > 0
      final firstCat = CategoryService.ofType(false).first.name;
      await tester.tap(find.text(firstCat).first);
      await tester.pump();
      await tester.tap(find.byTooltip('Lưu giao dịch'));
      await tester.pump();
      expect(find.text('Vui lòng nhập số tiền lớn hơn 0.'), findsOneWidget);
    },
  );
}
