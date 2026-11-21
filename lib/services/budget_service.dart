import '../models/budget.dart';
import '../models/expense.dart';
import 'currency_service.dart';
import 'hive_service.dart';
import 'transaction_summary_service.dart';

//Tổng hợp một ngân sách hạn mức so với số đã chi
class BudgetSummary {
  final double limit;
  final double spent;
  const BudgetSummary(this.limit, this.spent);

  bool get hasBudget => limit > 0;
  double get remaining => limit - spent;
  double get ratio => hasBudget ? spent / limit : 0;
  BudgetStatus get status => getBudgetStatus(spent, limit);
}

//Logic ngân sách dùng chung
//Ngân sách hàng tháng (tổng) được lưu như một Budget đặc biệt có
//category == [monthlyKey]; các Budget còn lại là ngân sách theo danh mục
class BudgetService {
  BudgetService._();

  static const String monthlyKey = '__monthly__';

  // Khóa danh mục của một giao dịch (ưu tiên title cho tương thích dữ liệu cũ).
  static String categoryOf(Expense e) => e.title;

  static bool _inMonth(Expense e, int month, int year) =>
      TransactionSummaryService.isInMonth(e, month, year);

  static double totalExpense(Iterable<Expense> all, int month, int year) =>
      TransactionSummaryService.totalExpense(all, month, year);

  static double totalIncome(Iterable<Expense> all, int month, int year) =>
      TransactionSummaryService.totalIncome(all, month, year);

  static double spentFor(
    Iterable<Expense> all,
    String category,
    int month,
    int year,
  ) {
    final primary = CurrencyService.primaryCurrency;
    var total = 0.0;
    for (final e in all) {
      if (e.isExpense &&
          categoryOf(e) == category &&
          _inMonth(e, month, year)) {
        final converted = CurrencyService.toPrimary(
          e.amount,
          from: e.accountCurrencyCode,
        );
        total = CurrencyService.add(total, converted, primary);
      }
    }
    return total;
  }

  // Mọi budget của tháng gồm cả ngân sách tổng
  static List<Budget> budgetsOf(Iterable<Budget> all, int month, int year) =>
      all.where((b) => b.month == month && b.year == year).toList();

  // Chỉ các ngân sách theo danh mục (bỏ ngân sách tổng)
  static List<Budget> categoryBudgets(
    Iterable<Budget> all,
    int month,
    int year,
  ) => budgetsOf(
    all,
    month,
    year,
  ).where((b) => b.category != monthlyKey).toList();

  static Budget? findBudget(
    Iterable<Budget> all,
    String category,
    int month,
    int year,
  ) {
    for (final b in all) {
      if (b.category == category && b.month == month && b.year == year) {
        return b;
      }
    }
    return null;
  }

  static Budget? monthlyBudget(Iterable<Budget> all, int month, int year) =>
      findBudget(all, monthlyKey, month, year);

  // Ngân sách hàng tháng: hạn mức tổng so với TỔNG chi của tháng
  static BudgetSummary summarizeMonthly(
    Iterable<Budget> budgets,
    Iterable<Expense> expenses,
    int month,
    int year,
  ) {
    final b = monthlyBudget(budgets, month, year);
    return BudgetSummary(
      b?.amountLimit ?? 0,
      totalExpense(expenses, month, year),
    );
  }

  // Ngân sách của một danh mục
  static BudgetSummary summarizeCategory(
    Iterable<Budget> budgets,
    Iterable<Expense> expenses,
    String category,
    int month,
    int year,
  ) {
    final b = findBudget(budgets, category, month, year);
    return BudgetSummary(
      b?.amountLimit ?? 0,
      spentFor(expenses, category, month, year),
    );
  }

  // Ghi dữ liệu (Hive)
  static Future<void> setBudget(
    String category,
    double amount,
    int month,
    int year,
  ) async {
    final box = HiveService.getBudgetBox();
    final existing = findBudget(box.values, category, month, year);
    if (existing != null) {
      existing.amountLimit = amount;
      await existing.save();
    } else {
      await box.add(
        Budget(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          category: category,
          amountLimit: amount,
          month: month,
          year: year,
        ),
      );
    }
  }

  static Future<void> removeBudget(String category, int month, int year) async {
    final b = findBudget(
      HiveService.getBudgetBox().values,
      category,
      month,
      year,
    );
    if (b != null) await b.delete();
  }

  // Nội dung cảnh báo sau khi thêm/sửa một khoản chi, hoặc null nếu không cần
  static String? alertMessageFrom(
    Iterable<Budget> budgets,
    Iterable<Expense> expenses,
    String category,
    DateTime date,
  ) {
    final cat = findBudget(budgets, category, date.month, date.year);
    if (cat != null) {
      final spent = spentFor(expenses, category, date.month, date.year);
      switch (getBudgetStatus(spent, cat.amountLimit)) {
        case BudgetStatus.exceeded:
          return 'Bạn đã vượt ngân sách "$category" ${CurrencyService.format(spent - cat.amountLimit)}';
        case BudgetStatus.warning:
          return 'Ngân sách "$category" đã dùng ${(spent / cat.amountLimit * 100).floor()}%';
        default:
          break;
      }
    }
    final m = summarizeMonthly(budgets, expenses, date.month, date.year);
    switch (m.status) {
      case BudgetStatus.exceeded:
        return 'Bạn đã vượt ngân sách tháng ${CurrencyService.format(m.spent - m.limit)}';
      case BudgetStatus.warning:
        return 'Ngân sách tháng đã dùng ${(m.ratio * 100).floor()}%';
      default:
        return null;
    }
  }

  // Bản dùng dữ liệu Hive thật
  static String? alertMessage(String category, DateTime date) =>
      alertMessageFrom(
        HiveService.getBudgetBox().values,
        HiveService.getBox().values,
        category,
        date,
      );
}
