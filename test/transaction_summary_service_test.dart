import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/controllers/home_controller.dart';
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
    await CurrencyService.setPrimaryCurrency('VND');
  });

  tearDown(() async {
    await Hive.close();
    if (tempDirectory.existsSync()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  group('TransactionSummaryService (B-03, A-02 & E-05)', () {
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

    test(
      'A-02: không cộng gộp thô VND và USD, quy đổi về tiền tệ chính',
      () async {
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
        expect(summary.currencyCode, 'VND');
        expect(summary.hasForeignCurrency, isTrue);
        expect(summary.totalExpense, 500000);
      },
    );

    test(
      'E-05: groupByDay nhóm đúng ngày giảm dần và bỏ qua chuyển khoản khỏi tổng ngày',
      () {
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
        expect(groups[0].date, DateTime(2026, 11, 12));
        expect(groups[0].totalIncome, 10000000);
        expect(groups[0].totalExpense, 0);
        expect(groups[1].date, DateTime(2026, 11, 10));
        expect(groups[1].items.length, 3);
        expect(groups[1].totalExpense, 100000);
        expect(groups[1].totalIncome, 0);
        expect(groups[1].items.first.title, 'Chuyển khoản');
        expect(groups[1].items.last.title, 'Cà phê');
      },
    );

    test(
      'E-04: HomeController previousMonth và nextMonth chuyển năm chính xác',
      () {
        final controller = HomeController(initialDate: DateTime(2026, 1, 15));
        controller.previousMonth();
        expect(controller.selectedMonth, 12);
        expect(controller.selectedYear, 2025);
        controller.nextMonth();
        expect(controller.selectedMonth, 1);
        expect(controller.selectedYear, 2026);
        controller.dispose();
      },
    );
  });
}
