import '../models/expense.dart';
import 'currency_service.dart';

class DailyTransactionGroup {
  final DateTime date;
  final List<Expense> items;
  final double totalIncome;
  final double totalExpense;
  final String currencyCode;

  const DailyTransactionGroup({
    required this.date,
    required this.items,
    required this.totalIncome,
    required this.totalExpense,
    required this.currencyCode,
  });
}

class MonthlySummary {
  final List<Expense> items;
  final double totalIncome;
  final double totalExpense;
  final String currencyCode;
  final bool hasForeignCurrency;

  const MonthlySummary({
    required this.items,
    required this.totalIncome,
    required this.totalExpense,
    required this.currencyCode,
    this.hasForeignCurrency = false,
  });

  double get balance =>
      CurrencyService.subtract(totalIncome, totalExpense, currencyCode);
}

/// Nguồn chân lý duy nhất để lọc giao dịch theo tháng và tính tổng thu/chi/số dư
/// quy đổi về tiền tệ chính hiện tại. Giao dịch chuyển khoản không bao giờ tính vào thu/chi.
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
    final primary = CurrencyService.primaryCurrency;
    final items = <Expense>[];
    var income = 0.0;
    var expense = 0.0;
    var hasForeign = false;

    for (final item in all) {
      if (!isInMonth(item, month, year)) continue;
      items.add(item);
      if (item.isTransfer) continue;
      final itemCode = CurrencyService.effectiveCode(item.accountCurrencyCode);
      if (itemCode != primary) hasForeign = true;
      final converted = CurrencyService.convert(
        item.amount,
        from: itemCode,
        to: primary,
      );
      if (item.isIncome) {
        income = CurrencyService.add(income, converted, primary);
      } else {
        expense = CurrencyService.add(expense, converted, primary);
      }
    }
    return MonthlySummary(
      items: items,
      totalIncome: income,
      totalExpense: expense,
      currencyCode: primary,
      hasForeignCurrency: hasForeign,
    );
  }

  static double totalIncome(Iterable<Expense> all, int month, int year) {
    final primary = CurrencyService.primaryCurrency;
    var total = 0.0;
    for (final item in all) {
      if (isInMonth(item, month, year) && item.isIncome && !item.isTransfer) {
        final converted = CurrencyService.toPrimary(
          item.amount,
          from: item.accountCurrencyCode,
        );
        total = CurrencyService.add(total, converted, primary);
      }
    }
    return total;
  }

  static double totalExpense(Iterable<Expense> all, int month, int year) {
    final primary = CurrencyService.primaryCurrency;
    var total = 0.0;
    for (final item in all) {
      if (isInMonth(item, month, year) && item.isExpense) {
        final converted = CurrencyService.toPrimary(
          item.amount,
          from: item.accountCurrencyCode,
        );
        total = CurrencyService.add(total, converted, primary);
      }
    }
    return total;
  }

  /// Nhóm danh sách giao dịch theo ngày (mới nhất lên đầu) và tính tổng thu/chi mỗi ngày.
  /// Giao dịch chuyển khoản vẫn hiện trong danh sách ngày nhưng không cộng vào tổng thu/chi.
  static List<DailyTransactionGroup> groupByDay(Iterable<Expense> items) {
    final primary = CurrencyService.primaryCurrency;
    final grouped = <DateTime, List<Expense>>{};
    for (final item in items) {
      final dayKey = DateTime(item.date.year, item.date.month, item.date.day);
      grouped.putIfAbsent(dayKey, () => <Expense>[]).add(item);
    }

    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return sortedDays.map((day) {
      final dayItems = List<Expense>.from(grouped[day]!)
        ..sort((a, b) => b.date.compareTo(a.date));
      var income = 0.0;
      var expense = 0.0;
      for (final item in dayItems) {
        if (item.isTransfer) continue;
        final converted = CurrencyService.toPrimary(
          item.amount,
          from: item.accountCurrencyCode,
        );
        if (item.isIncome) {
          income = CurrencyService.add(income, converted, primary);
        } else {
          expense = CurrencyService.add(expense, converted, primary);
        }
      }
      return DailyTransactionGroup(
        date: day,
        items: dayItems,
        totalIncome: income,
        totalExpense: expense,
        currencyCode: primary,
      );
    }).toList();
  }
}
