import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/budget_service.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/services/transaction_summary_service.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('summary-service-');
    Hive.init(tempDirectory.path);
    await Hive.openBox<dynamic>('app_settings');
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  group('TransactionSummaryService (B-03 & A-02)', () {
    final samples = <Expense>[
      Expense(
        title: 'Lương',
        amount: 10000000,
        category: 'Lương',
        date: DateTime(2026, 4, 1),
        isIncome: true,
        accountCurrencyCode: 'VND',
      ),
      Expense(
        title: 'Đồ ăn',
        amount: 250000,
        category: 'Đồ ăn',
        date: DateTime(2026, 4, 5),
        isIncome: false,
        accountCurrencyCode: 'VND',
      ),
      Expense(
        title: 'Chuyển khoản',
        amount: 2000000,
        category: 'Chuyển khoản',
        date: DateTime(2026, 4, 6),
        isIncome: false,
        transactionType: 'transfer',
        accountCurrencyCode: 'VND',
      ),
      Expense(
        title: 'Tháng trước',
        amount: 999000,
        category: 'Mua sắm',
        date: DateTime(2026, 3, 20),
        isIncome: false,
        accountCurrencyCode: 'VND',
      ),
    ];

    test('lọc đúng tháng và không tính chuyển khoản vào thu/chi', () {
      final summary = TransactionSummaryService.summarizeMonth(
        samples,
        4,
        2026,
      );
      expect(summary.items.length, 3);
      expect(summary.totalIncome, 10000000);
      expect(summary.totalExpense, 250000);
      expect(summary.balance, 9750000);
      expect(summary.hasForeignCurrency, isFalse);
    });

    test('BudgetService trả về cùng kết quả với TransactionSummaryService', () {
      expect(
        BudgetService.totalIncome(samples, 4, 2026),
        TransactionSummaryService.totalIncome(samples, 4, 2026),
      );
      expect(
        BudgetService.totalExpense(samples, 4, 2026),
        TransactionSummaryService.totalExpense(samples, 4, 2026),
      );
    });

    test('A-02: không cộng gộp thô VND và USD, quy đổi về tiền tệ chính', () async {
      await CurrencyService.setPrimaryCurrency('VND');
      await CurrencyService.setCustomRateToPrimary('USD', 25000);

      final multiCurrency = <Expense>[
        Expense(
          title: 'Đồ ăn',
          amount: 250000,
          category: 'Đồ ăn',
          date: DateTime(2026, 4, 5),
          isIncome: false,
          accountCurrencyCode: 'VND',
        ),
        Expense(
          title: 'Mua sắm',
          amount: 10,
          category: 'Mua sắm',
          date: DateTime(2026, 4, 6),
          isIncome: false,
          accountCurrencyCode: 'USD',
        ),
      ];

      final summary = TransactionSummaryService.summarizeMonth(
        multiCurrency,
        4,
        2026,
      );
      // 250.000 VND + 10 USD * 25.000 = 500.000 VND (không phải 250.010!)
      expect(summary.currencyCode, 'VND');
      expect(summary.hasForeignCurrency, isTrue);
      expect(summary.totalExpense, 500000);
    });
  });
}
