import '../models/expense.dart';

class MonthlySummary {
  final List<Expense> items;
  final double totalIncome;
  final double totalExpense;

  const MonthlySummary({
    required this.items,
    required this.totalIncome,
    required this.totalExpense,
  });

  double get balance => totalIncome - totalExpense;
}

/// Nguồn chân lý duy nhất để lọc giao dịch theo tháng và tính tổng thu/chi/số dư.
/// Giao dịch chuyển khoản ([Expense.isTransfer]) không bao giờ được tính vào thu/chi.
class TransactionSummaryService {
  TransactionSummaryService._();

  static bool isInMonth(Expense expense, int month, int year) =>
      expense.date.month == month && expense.date.year == year;

  static List<Expense> forMonth(
    Iterable<Expense> all,
    int month,
    int year,
  ) => all.where((e) => isInMonth(e, month, year)).toList();

  static MonthlySummary summarizeMonth(
    Iterable<Expense> all,
    int month,
    int year,
  ) {
    final items = <Expense>[];
    var income = 0.0;
    var expense = 0.0;
    for (final item in all) {
      if (!isInMonth(item, month, year)) continue;
      items.add(item);
      if (item.isTransfer) continue;
      if (item.isIncome) {
        income += item.amount;
      } else {
        expense += item.amount;
      }
    }
    return MonthlySummary(
      items: items,
      totalIncome: income,
      totalExpense: expense,
    );
  }

  static double totalIncome(Iterable<Expense> all, int month, int year) {
    var total = 0.0;
    for (final item in all) {
      if (isInMonth(item, month, year) && item.isIncome && !item.isTransfer) {
        total += item.amount;
      }
    }
    return total;
  }

  static double totalExpense(Iterable<Expense> all, int month, int year) {
    var total = 0.0;
    for (final item in all) {
      if (isInMonth(item, month, year) && item.isExpense) {
        total += item.amount;
      }
    }
    return total;
  }
}
