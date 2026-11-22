import 'package:flutter/material.dart';

import 'models/account.dart';
import 'models/category_model.dart';
import 'models/expense.dart';
import 'screens/about_privacy_screen.dart';
import 'screens/add_account_screen.dart';
import 'screens/add_category_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/budget_manage_screen.dart';
import 'screens/budget_settings_screen.dart';
import 'screens/category_settings_screen.dart';
import 'screens/currency_picker_screen.dart';
import 'screens/main_shell.dart';
import 'screens/manage_accounts_screen.dart';
import 'screens/pin_lock_screen.dart';
import 'screens/search_screen.dart';

class AddExpenseArgs {
  final Expense? expense;
  const AddExpenseArgs({this.expense});
}

class AddAccountArgs {
  final Account? account;
  const AddAccountArgs({this.account});
}

class CurrencyPickerArgs {
  final String selected;
  const CurrencyPickerArgs({required this.selected});
}

class BudgetManageArgs {
  final int? initialMonth;
  final int? initialYear;
  const BudgetManageArgs({this.initialMonth, this.initialYear});
}

class BudgetSettingsArgs {
  final int month;
  final int year;
  const BudgetSettingsArgs({required this.month, required this.year});
}

class CategorySettingsArgs {
  final bool isIncome;
  const CategorySettingsArgs({this.isIncome = false});
}

class AddCategoryArgs {
  final CategoryModel? category;
  final CategoryType type;
  const AddCategoryArgs({this.category, this.type = CategoryType.expense});
}

class PinManagementArgs {
  final bool enabled;
  const PinManagementArgs({required this.enabled});
}

class PinEntryArgs {
  final String title;
  final VoidCallback? onVerified;
  const PinEntryArgs({required this.title, this.onVerified});
}

/// Tập trung toàn bộ tên route và hàm định tuyến [onGenerateRoute] của ứng dụng.
/// Mọi tham số route bắt buộc dùng class arguments có kiểu rõ ràng.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String addExpense = '/expense/add';
  static const String search = '/search';
  static const String addAccount = '/account/add';
  static const String manageAccounts = '/account/manage';
  static const String currencyPicker = '/currency/picker';
  static const String budgetManage = '/budget/manage';
  static const String budgetSettings = '/budget/settings';
  static const String categorySettings = '/category/settings';
  static const String addCategory = '/category/add';
  static const String pinManagement = '/pin/manage';
  static const String pinEntry = '/pin/entry';
  static const String aboutPrivacy = '/about/privacy';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
      case addExpense:
        final args = settings.arguments as AddExpenseArgs?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AddExpenseScreen(expense: args?.expense),
        );
      case search:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SearchScreen(),
        );
      case addAccount:
        final args = settings.arguments as AddAccountArgs?;
        return MaterialPageRoute<Account?>(
          settings: settings,
          builder: (_) => AddAccountScreen(account: args?.account),
        );
      case manageAccounts:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ManageAccountsScreen(),
        );
      case currencyPicker:
        final args = settings.arguments as CurrencyPickerArgs;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => CurrencyPickerScreen(selected: args.selected),
        );
      case budgetManage:
        final args = settings.arguments as BudgetManageArgs?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BudgetManageScreen(
            initialMonth: args?.initialMonth,
            initialYear: args?.initialYear,
          ),
        );
      case budgetSettings:
        final args = settings.arguments as BudgetSettingsArgs;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              BudgetSettingsScreen(month: args.month, year: args.year),
        );
      case categorySettings:
        final args = settings.arguments as CategorySettingsArgs?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              CategorySettingsScreen(isIncome: args?.isIncome ?? false),
        );
      case addCategory:
        final args = settings.arguments as AddCategoryArgs?;
        return MaterialPageRoute<bool?>(
          settings: settings,
          builder: (_) => AddCategoryScreen(
            category: args?.category,
            type: args?.type ?? CategoryType.expense,
          ),
        );
      case pinManagement:
        final args = settings.arguments as PinManagementArgs;
        return MaterialPageRoute<bool?>(
          settings: settings,
          builder: (_) => PinManagementScreen(enabled: args.enabled),
        );
      case pinEntry:
        final args = settings.arguments as PinEntryArgs;
        return MaterialPageRoute<bool?>(
          settings: settings,
          builder: (_) =>
              PinEntryScreen(title: args.title, onVerified: args.onVerified),
        );
      case aboutPrivacy:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutPrivacyScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
    }
  }
}
