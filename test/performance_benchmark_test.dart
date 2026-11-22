import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/budget_service.dart';
import 'package:money_checker/services/chart_analytics_service.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/services/excel_service.dart';
import 'package:money_checker/services/transaction_summary_service.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('perf-benchmark-');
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

  test(
    'G-01: Benchmark 10.000 giao dịch cho summarizeMonth, groupByDay, Chart và Budget',
    () {
      const totalCount = 10000;
      final categories = ['Ăn uống', 'Di chuyển', 'Mua sắm', 'Hóa đơn', 'Giải trí'];
      final expenses = List<Expense>.generate(totalCount, (i) {
        final month = (i % 12) + 1;
        final day = ((i ~/ 12) % 28) + 1;
        final isIncome = i % 7 == 0;
        final isTransfer = i % 11 == 0;
        final cat = isTransfer
            ? 'Chuyển khoản'
            : categories[i % categories.length];
        return Expense(
          title: cat,
          category: cat,
          amount: 10000.0 + (i % 500) * 1000.0,
          date: DateTime(2026, month, day, i % 24, i % 60),
          isIncome: isIncome && !isTransfer,
          transactionType: isTransfer
              ? 'transfer'
              : (isIncome ? 'income' : 'expense'),
          accountCurrencyCode: 'VND',
        );
      });

      final swSummary = Stopwatch()..start();
      final summary = TransactionSummaryService.summarizeMonth(expenses, 11, 2026);
      final groups = TransactionSummaryService.groupByDay(summary.items);
      swSummary.stop();

      final swChart = Stopwatch()..start();
      final filtered = ChartAnalyticsService.filter(
        expenses,
        isIncome: false,
        mode: ChartMode.month,
        selected: DateTime(2026, 11, 1),
      );
      final byCat = ChartAnalyticsService.groupByCategory(filtered);
      swChart.stop();

      final swBudget = Stopwatch()..start();
      final budgets = [
        Budget(
          id: 'b_total',
          category: BudgetService.monthlyKey,
          amountLimit: 50000000,
          month: 11,
          year: 2026,
        ),
        for (final cat in categories)
          Budget(
            id: 'b_$cat',
            category: cat,
            amountLimit: 10000000,
            month: 11,
            year: 2026,
          ),
      ];
      final monthly = BudgetService.summarizeMonthly(budgets, expenses, 11, 2026);
      swBudget.stop();

      debugPrint(
        '[BENCHMARK 10,000 tx] '
        'summarizeMonth+groupByDay=${swSummary.elapsedMilliseconds}ms '
        '(${summary.items.length} items, ${groups.length} days) | '
        'Chart=${swChart.elapsedMilliseconds}ms (${byCat.length} cats) | '
        'Budget=${swBudget.elapsedMilliseconds}ms (spent=${monthly.spent})',
      );

      expect(summary.items.length, greaterThan(800));
      expect(groups.length, 28);
      expect(byCat.length, categories.length);
      expect(monthly.spent, greaterThan(0));
      // Đảm bảo chạy rất nhanh (không có vòng lặp O(n²))
      expect(swSummary.elapsedMilliseconds, lessThan(500));
      expect(swChart.elapsedMilliseconds, lessThan(500));
      expect(swBudget.elapsedMilliseconds, lessThan(500));
    },
  );

  test('G-04: ExcelService.buildXlsxBytes tạo file .xlsx hợp lệ trên isolate', () async {
    final samples = List<Expense>.generate(
      200,
      (i) => Expense(
        title: 'Chi tiêu &$i',
        category: 'Ăn uống',
        amount: 25000.0 + i,
        note: 'Ghi chú <test> $i',
        date: DateTime(2026, 11, (i % 28) + 1),
        isIncome: false,
      ),
    );
    final bytes = await ExcelService.buildXlsxBytes(samples);
    expect(bytes.isNotEmpty, isTrue);

    final archive = ZipDecoder().decodeBytes(bytes);
    final sheet = archive.findFile('xl/worksheets/sheet1.xml');
    expect(sheet, isNotNull);
    final xml = utf8.decode(sheet!.content as List<int>);
    // Kiểm tra tham chiếu ô dòng 2 đúng chuẩn A2..I2 và escape XML ký tự đặc biệt
    expect(xml, contains('r="A2"'));
    expect(xml, contains('Chi tiêu &amp;0'));
    expect(xml, contains('&lt;test&gt;'));
  });
}
