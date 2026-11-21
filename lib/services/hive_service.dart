import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../models/budget.dart';
import '../models/account.dart';

class HiveService {
  static const String boxName = "expense_box";

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ExpenseAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(BudgetAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(AccountAdapter());
    }
    await Hive.openBox<Expense>(boxName);
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<Account>('account_box');
    await Hive.openBox<dynamic>('app_settings');
  }

  static Box<Expense> getBox() => Hive.box<Expense>(boxName);
  static Box<Budget> getBudgetBox() => Hive.box<Budget>('budget_box');
  static Box<Account> getAccountBox() => Hive.box<Account>('account_box');

  static Box<dynamic> get settings => Hive.box<dynamic>('app_settings');

  // --- HÀM CRUD BỔ SUNG CHO TV2 ---

  // 1. Thêm mới giao dịch
  static Future<void> addExpense(Expense expense) async {
    final box = getBox();
    await box.add(expense); // Hive tự động cấp key tăng dần
  }

  // 2. Cập nhật giao dịch
  static Future<void> updateExpense(Expense expense) async {
    await expense.save(); // HiveObject hỗ trợ gọi .save() trực tiếp
  }

  // 3. Xóa giao dịch
  static Future<void> deleteExpense(Expense expense) async {
    await expense.delete(); // HiveObject hỗ trợ gọi .delete() trực tiếp
  }

  // 4. Lấy danh sách lọc theo Tháng & Năm
  static List<Expense> getExpensesByMonth(DateTime date) {
    final box = getBox();
    return box.values.where((item) {
      return item.date.month == date.month && item.date.year == date.year;
    }).toList();
  }

  // 5. Tính tổng Thu
  static double getTotalIncome(List<Expense> list) {
    return list
        .where((e) => e.isIncome && !e.isTransfer)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // 6. Tính tổng Chi
  static double getTotalExpense(List<Expense> list) {
    return list
        .where((e) => e.isExpense)
        .fold(0.0, (sum, item) => sum + item.amount);
  }
}
