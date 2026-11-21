import 'package:flutter_test/flutter_test.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/budget_service.dart';
import 'package:money_checker/services/transaction_summary_service.dart';

void main() {
  group('TransactionSummaryService (B-03)', () {
    final samples = <Expense>[
      Expense(
        title: 'Lương',
        amount: 10000000,
        category: 'Lương',
        date: DateTime(2026, 4, 1),
        isIncome: true,
      ),
      Expense(
        title: 'Đồ ăn',
        amount: 250000,
        category: 'Đồ ăn',
        date: DateTime(2026, 4, 5),
        isIncome: false,
      ),
      Expense(
        title: 'Chuyển khoản',
        amount: 2000000,
        category: 'Chuyển khoản',
        date: DateTime(2026, 4, 6),
        isIncome: false,
        transactionType: 'transfer',
      ),
      Expense(
        title: 'Tháng trước',
        amount: 999000,
        category: 'Mua sắm',
        date: DateTime(2026, 3, 20),
        isIncome: false,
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
  });
}
