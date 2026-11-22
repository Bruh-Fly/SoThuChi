import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/controllers/home_controller.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/services/transaction_summary_service.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('summary-service-test-');
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>('app_settings');
    await CurrencyService.setPrimaryCurrency('VND');
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('groupByDay nhóm đúng ngày giảm dần và bỏ qua chuyển khoản khỏi tổng ngày', () {
    final items = [
      Expense(
        title: 'Cà phê',
        category: 'Ăn uống',
        amount: 35000,
        note: '',
        date: DateTime(2026, 11, 10, 8, 0),
        isIncome: false,
      ),
      Expense(
        title: 'Ăn trưa',
        category: 'Ăn uống',
        amount: 65000,
        note: '',
        date: DateTime(2026, 11, 10, 12, 30),
        isIncome: false,
      ),
      Expense(
        title: 'Chuyển khoản',
        category: 'Chuyển khoản',
        amount: 500000,
        note: '',
        date: DateTime(2026, 11, 10, 14, 0),
        isIncome: false,
        transactionType: 'transfer',
      ),
      Expense(
        title: 'Lương',
        category: 'Lương',
        amount: 10000000,
        note: '',
        date: DateTime(2026, 11, 12, 9, 0),
        isIncome: true,
      ),
    ];

    final groups = TransactionSummaryService.groupByDay(items);
    expect(groups.length, 2);

    // Ngày mới nhất (12/11) lên đầu
    expect(groups[0].date, DateTime(2026, 11, 12));
    expect(groups[0].totalIncome, 10000000);
    expect(groups[0].totalExpense, 0);
    expect(groups[0].items.length, 1);

    // Ngày 10/11: 3 item (gồm chuyển khoản), nhưng tổng chi chỉ 35k + 65k = 100k
    expect(groups[1].date, DateTime(2026, 11, 10));
    expect(groups[1].items.length, 3);
    expect(groups[1].totalExpense, 100000);
    expect(groups[1].totalIncome, 0);
    // Trong cùng ngày, mới nhất lên đầu (14:00 -> 12:30 -> 08:00)
    expect(groups[1].items.first.title, 'Chuyển khoản');
    expect(groups[1].items.last.title, 'Cà phê');
  });

  test('HomeController previousMonth và nextMonth chuyển năm chính xác', () {
    final controller = HomeController(initialDate: DateTime(2026, 1, 15));
    controller.previousMonth();
    expect(controller.selectedMonth, 12);
    expect(controller.selectedYear, 2025);

    controller.nextMonth();
    expect(controller.selectedMonth, 1);
    expect(controller.selectedYear, 2026);
    controller.dispose();
  });
}
