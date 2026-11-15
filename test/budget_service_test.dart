import 'package:flutter_test/flutter_test.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/budget_service.dart';

Expense _e(String cat, double amount, DateTime date, {bool income = false}) =>
    Expense(title: cat, amount: amount, category: cat, date: date, isIncome: income);

Budget _b(String cat, double limit, {int month = 10, int year = 2026}) =>
    Budget(id: '$cat$month$year', category: cat, amountLimit: limit, month: month, year: year);

void main() {
  final oct = DateTime(2026, 10, 5);
  final sep = DateTime(2026, 9, 5);

  group('getBudgetStatus', () {
    test('none / normal / warning / exceeded', () {
      expect(getBudgetStatus(0, 0), BudgetStatus.none);
      expect(getBudgetStatus(500, 1000), BudgetStatus.normal);
      expect(getBudgetStatus(800, 1000), BudgetStatus.warning);
      expect(getBudgetStatus(1000, 1000), BudgetStatus.exceeded);
      expect(getBudgetStatus(1500, 1000), BudgetStatus.exceeded);
    });
  });

  group('BudgetService tính toán', () {
    final expenses = [
      _e('Đồ ăn', 300000, oct),
      _e('Đồ ăn', 200000, oct),
      _e('Đồ ăn', 999999, sep), // tháng khác
      _e('Đi lại', 100000, oct),
      _e('Lương', 5000000, oct, income: true),
    ];

    test('spentFor chỉ tính chi, đúng danh mục và đúng tháng', () {
      expect(BudgetService.spentFor(expenses, 'Đồ ăn', 10, 2026), 500000);
      expect(BudgetService.spentFor(expenses, 'Đồ ăn', 9, 2026), 999999);
      expect(BudgetService.spentFor(expenses, 'Lương', 10, 2026), 0);
    });

    test('totalExpense / totalIncome', () {
      expect(BudgetService.totalExpense(expenses, 10, 2026), 600000);
      expect(BudgetService.totalIncome(expenses, 10, 2026), 5000000);
    });

    test('summarizeMonthly: hạn mức tổng so với TỔNG chi của tháng', () {
      final budgets = [
        _b(BudgetService.monthlyKey, 1000000),
        _b('Đồ ăn', 400000), // ngân sách danh mục không ảnh hưởng ngân sách tổng
      ];
      final s = BudgetService.summarizeMonthly(budgets, expenses, 10, 2026);
      expect(s.limit, 1000000);
      expect(s.spent, 600000); // gồm cả "Đi lại" 100000
      expect(s.remaining, 400000);
      expect(s.ratio, 0.6);
      expect(s.status, BudgetStatus.normal);
    });

    test('summarizeMonthly không có ngân sách tổng', () {
      final s = BudgetService.summarizeMonthly([], expenses, 10, 2026);
      expect(s.hasBudget, false);
      expect(s.status, BudgetStatus.none);
    });

    test('summarizeCategory và categoryBudgets', () {
      final budgets = [_b(BudgetService.monthlyKey, 1000000), _b('Đồ ăn', 400000)];
      final s = BudgetService.summarizeCategory(budgets, expenses, 'Đồ ăn', 10, 2026);
      expect(s.spent, 500000);
      expect(s.status, BudgetStatus.exceeded);
      expect(BudgetService.categoryBudgets(budgets, 10, 2026).length, 1);
    });
  });

  group('alertMessageFrom', () {
    final budgets = [_b('Đồ ăn', 1000000)];

    test('không có ngân sách -> null', () {
      expect(BudgetService.alertMessageFrom(budgets, [_e('Đi lại', 5, oct)], 'Đi lại', oct), isNull);
    });

    test('dưới 80% -> null', () {
      expect(BudgetService.alertMessageFrom(budgets, [_e('Đồ ăn', 700000, oct)], 'Đồ ăn', oct), isNull);
    });

    test('từ 80% -> cảnh báo', () {
      final msg = BudgetService.alertMessageFrom(budgets, [_e('Đồ ăn', 850000, oct)], 'Đồ ăn', oct);
      expect(msg, contains('85%'));
    });

    test('vượt -> báo số tiền vượt', () {
      final msg = BudgetService.alertMessageFrom(budgets, [_e('Đồ ăn', 1200000, oct)], 'Đồ ăn', oct);
      expect(msg, contains('vượt'));
      expect(msg, contains('200.000'));
    });

    test('chỉ có ngân sách tổng và đã vượt -> báo vượt ngân sách tháng', () {
      final b = [_b(BudgetService.monthlyKey, 500000)];
      final msg = BudgetService.alertMessageFrom(b, [_e('Đi lại', 600000, oct)], 'Đi lại', oct);
      expect(msg, contains('ngân sách tháng'));
      expect(msg, contains('100.000'));
    });
  });
}
