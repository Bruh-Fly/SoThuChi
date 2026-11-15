import 'package:flutter_test/flutter_test.dart';
import 'package:money_checker/models/expense.dart';

void main() {
  group('Expense Model Tests', () {
    test('Expense instance creates with correct values', () {
      final now = DateTime.now();
      final expense = Expense(
        title: 'Mua sắm',
        amount: 150000,
        category: 'Mua sắm',
        date: now,
        isIncome: false,
      );

      expect(expense.title, 'Mua sắm');
      expect(expense.amount, 150000);
      expect(expense.category, 'Mua sắm');
      expect(expense.date, now);
      expect(expense.isIncome, false);
    });

    test('Income expense creates with correct isIncome flag', () {
      final now = DateTime.now();
      final income = Expense(
        title: 'Lương',
        amount: 15000000,
        category: 'Lương',
        date: now,
        isIncome: true,
      );

      expect(income.isIncome, true);
      expect(income.amount, 15000000);
    });
  });
}
