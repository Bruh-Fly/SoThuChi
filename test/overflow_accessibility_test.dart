import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/screens/add_expense_screen.dart';
import 'package:money_checker/screens/home_screen.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/theme/app_theme.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp('overflow-test-');
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AccountAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    final expenseBox = await Hive.openBox<Expense>(HiveService.boxName);
    await Hive.openBox<Account>('account_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
    await CategoryService.initialize();

    final now = DateTime.now();
    await expenseBox.addAll([
      Expense(
        title: 'Ăn uống nhà hàng cuối tuần cùng gia đình',
        category: 'Ăn uống nhà hàng cuối tuần cùng gia đình',
        amount: 12500000,
        note: 'Ghi chú dài kiểm tra tràn chữ ở màn hình nhỏ 320dp',
        date: now,
        isIncome: false,
      ),
      Expense(
        title: 'Lương tháng',
        category: 'Lương tháng',
        amount: 95000000,
        note: 'Thu nhập chính',
        date: now,
        isIncome: true,
      ),
    ]);
  });

  Future<void> pumpAt({
    required WidgetTester tester,
    required Widget child,
    required ThemeData theme,
    Size size = const Size(320, 640),
    double textScale = 2.0,
    Future<void> Function(WidgetTester)? afterPump,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details);
    };
    addTearDown(() {
      FlutterError.onError = previousOnError;
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        builder: (context, widget) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: widget!,
        ),
        home: child,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    if (afterPump != null) {
      await afterPump(tester);
    }

    expect(
      errors,
      isEmpty,
      reason: errors.map((e) => e.exceptionAsString()).join('\n'),
    );
  }

  testWidgets(
    'HomeScreen không tràn chữ ở 320dp và textScaler 2.0 (Light & Dark)',
    timeout: const Timeout(Duration(seconds: 25)),
    (tester) async {
      await pumpAt(
        tester: tester,
        child: const HomeScreen(),
        theme: AppTheme.light(),
      );
      await pumpAt(
        tester: tester,
        child: const HomeScreen(),
        theme: AppTheme.dark(),
      );
    },
  );

  testWidgets(
    'AddExpenseScreen (kể cả bàn phím nhập tiền) không tràn ở 320dp và textScaler 2.0',
    timeout: const Timeout(Duration(seconds: 25)),
    (tester) async {
      Future<void> openKeypad(WidgetTester t) async {
        final firstCat = CategoryService.ofType(false).first.name;
        await t.tap(find.text(firstCat).first);
        await t.pump();
        await t.pump(const Duration(milliseconds: 200));
      }

      await pumpAt(
        tester: tester,
        child: const AddExpenseScreen(),
        theme: AppTheme.light(),
        afterPump: openKeypad,
      );
      await pumpAt(
        tester: tester,
        child: const AddExpenseScreen(),
        theme: AppTheme.dark(),
        afterPump: openKeypad,
      );
    },
  );

  testWidgets(
    'PinEntryScreen & PinManagementScreen không tràn ở 320dp (dọc & ngang) và textScaler 2.0',
    timeout: const Timeout(Duration(seconds: 25)),
    (tester) async {
      // Dọc 320x568
      await pumpAt(
        tester: tester,
        child: const PinEntryScreen(title: 'Nhập mã PIN để mở khóa'),
        theme: AppTheme.light(),
        size: const Size(320, 568),
      );
      // Ngang 568x320 (kiểm tra cuộn được theo D-08)
      await pumpAt(
        tester: tester,
        child: const PinEntryScreen(title: 'Nhập mã PIN để mở khóa'),
        theme: AppTheme.dark(),
        size: const Size(568, 320),
      );
      // PinManagementScreen ở 320x568
      await pumpAt(
        tester: tester,
        child: const PinManagementScreen(enabled: false),
        theme: AppTheme.light(),
        size: const Size(320, 568),
      );
    },
  );
}
