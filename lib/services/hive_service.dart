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

  // Các hàm CRUD giao dịch cơ bản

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
}
