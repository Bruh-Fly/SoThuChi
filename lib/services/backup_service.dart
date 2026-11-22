import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import '../models/account.dart';
import '../models/budget.dart';
import '../models/category_model.dart';
import '../models/expense.dart';
import '../repositories/category_repository.dart';
import 'backup_codec.dart';
import 'category_service.dart';
import 'hive_service.dart';

Uint8List _encodeBackupJsonBytes(Map<String, dynamic> payloadMap) {
  final text = const JsonEncoder.withIndent('  ').convert(payloadMap);
  return Uint8List.fromList(utf8.encode(text));
}

class BackupValidationException implements Exception {
  final String message;
  const BackupValidationException(this.message);

  @override
  String toString() => message;
}

enum RestoreMode { merge, replace }

class BackupPayload {
  final int schemaVersion;
  final DateTime exportedAt;
  final String amountRepresentation;
  final List<Account> accounts;
  final List<CategoryModel> categories;
  final List<Budget> budgets;
  final List<Expense> expenses;

  const BackupPayload({
    required this.schemaVersion,
    required this.exportedAt,
    required this.amountRepresentation,
    required this.accounts,
    required this.categories,
    required this.budgets,
    required this.expenses,
  });
}

class RestoreResult {
  final RestoreMode mode;
  final int accountsAdded;
  final int categoriesAdded;
  final int budgetsAdded;
  final int expensesAdded;
  final int skippedDuplicates;

  const RestoreResult({
    required this.mode,
    required this.accountsAdded,
    required this.categoriesAdded,
    required this.budgetsAdded,
    required this.expensesAdded,
    required this.skippedDuplicates,
  });
}

/// Dịch vụ sao lưu và khôi phục toàn bộ dữ liệu ứng dụng dưới định dạng JSON có [schemaVersion].
/// Không sao lưu thông tin PIN (pin_hash/pin_salt) để đảm bảo bảo mật.
class BackupService {
  BackupService._();

  static const int currentSchemaVersion = 1;
  static const int maxSupportedSchemaVersion = 1;
  static const String appIdentifier = 'money_checker';
  static const String currentAmountRepresentation = 'decimal_double';

  static const String lastBackupAtKey = 'last_backup_at';
  static const String autoBackupBeforeReplaceKey = 'auto_backup_before_replace';
  static const String autoBackupBeforeReplaceAtKey =
      'auto_backup_before_replace_at';

  static String exportJsonString({DateTime? now}) => BackupCodec.encode(
    exportedAt: now ?? DateTime.now(),
    accounts: HiveService.getAccountBox().values,
    categories: CategoryService.all,
    budgets: HiveService.getBudgetBox().values,
    expenses: HiveService.getBox().values,
  );

  static Future<Uint8List> exportJsonBytesAsync({DateTime? now}) {
    final map = BackupCodec.toMap(
      exportedAt: now ?? DateTime.now(),
      accounts: HiveService.getAccountBox().values,
      categories: CategoryService.all,
      budgets: HiveService.getBudgetBox().values,
      expenses: HiveService.getBox().values,
    );
    return compute(_encodeBackupJsonBytes, map);
  }

  static Future<void> exportAndShare() async {
    final now = DateTime.now();
    final bytes = await exportJsonBytesAsync(now: now);
    final stamp =
        '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final fileName = 'so_thu_chi_backup_$stamp.json';

    await Share.shareXFiles([
      XFile.fromData(bytes, mimeType: 'application/json', name: fileName),
    ], text: 'Bản sao lưu Sổ thu chi');

    await HiveService.settings.put(lastBackupAtKey, now.toIso8601String());
  }

  static Future<BackupPayload?> pickAndParseBackupFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      throw const BackupValidationException(
        'Không thể đọc nội dung tệp đã chọn. Vui lòng thử lại.',
      );
    }
    return parseAndValidateBytes(bytes, fileName: file.name);
  }

  static BackupPayload parseAndValidateBytes(
    Uint8List bytes, {
    String? fileName,
  }) => BackupCodec.decodeBytes(bytes, fileName: fileName);

  static BackupPayload parseAndValidateJson(String jsonText) =>
      BackupCodec.decodeJson(jsonText);

  static Future<RestoreResult> restore(
    BackupPayload payload, {
    required RestoreMode mode,
  }) async {
    final previousSnapshotJson = exportJsonString();
    final previousPayload = parseAndValidateJson(previousSnapshotJson);

    if (mode == RestoreMode.replace) {
      await HiveService.settings.put(
        autoBackupBeforeReplaceKey,
        previousSnapshotJson,
      );
      await HiveService.settings.put(
        autoBackupBeforeReplaceAtKey,
        DateTime.now().toIso8601String(),
      );
    }

    try {
      return mode == RestoreMode.replace
          ? await _applyReplace(payload)
          : await _applyMerge(payload);
    } catch (_) {
      await _rollback(previousPayload);
      rethrow;
    }
  }

  static Future<RestoreResult> _applyReplace(BackupPayload payload) async {
    final accountBox = HiveService.getAccountBox();
    final budgetBox = HiveService.getBudgetBox();
    final expenseBox = HiveService.getBox();

    await accountBox.clear();
    for (final account in payload.accounts) {
      await accountBox.add(BackupCodec.cloneAccount(account));
    }

    await HiveService.settings.put(
      CategoryRepository.storageKey,
      payload.categories.map((c) => c.toMap()).toList(growable: false),
    );

    await budgetBox.clear();
    for (final budget in payload.budgets) {
      await budgetBox.add(BackupCodec.cloneBudget(budget));
    }

    await expenseBox.clear();
    for (final expense in payload.expenses) {
      await expenseBox.add(BackupCodec.cloneExpense(expense));
    }

    return RestoreResult(
      mode: RestoreMode.replace,
      accountsAdded: payload.accounts.length,
      categoriesAdded: payload.categories.length,
      budgetsAdded: payload.budgets.length,
      expensesAdded: payload.expenses.length,
      skippedDuplicates: 0,
    );
  }

  static Future<RestoreResult> _applyMerge(BackupPayload payload) async {
    final accountBox = HiveService.getAccountBox();
    final budgetBox = HiveService.getBudgetBox();
    final expenseBox = HiveService.getBox();

    var accountsAdded = 0;
    var categoriesAdded = 0;
    var budgetsAdded = 0;
    var expensesAdded = 0;
    var skipped = 0;

    final existingAccountIds = accountBox.values.map((a) => a.id).toSet();
    for (final account in payload.accounts) {
      if (existingAccountIds.contains(account.id)) {
        skipped++;
        continue;
      }
      await accountBox.add(BackupCodec.cloneAccount(account));
      existingAccountIds.add(account.id);
      accountsAdded++;
    }

    final currentCategories = CategoryService.all.toList();
    final existingCatIds = currentCategories.map((c) => c.id).toSet();
    final existingCatNameKeys = currentCategories
        .map((c) => '${c.type.name}|${c.name.trim().toLowerCase()}')
        .toSet();
    for (final category in payload.categories) {
      final nameKey =
          '${category.type.name}|${category.name.trim().toLowerCase()}';
      if (existingCatIds.contains(category.id) ||
          existingCatNameKeys.contains(nameKey)) {
        skipped++;
        continue;
      }
      final nextOrder = currentCategories
          .where((c) => c.type == category.type)
          .length;
      currentCategories.add(category.copyWith(sortOrder: nextOrder));
      existingCatIds.add(category.id);
      existingCatNameKeys.add(nameKey);
      categoriesAdded++;
    }
    if (categoriesAdded > 0) {
      await HiveService.settings.put(
        CategoryRepository.storageKey,
        currentCategories.map((c) => c.toMap()).toList(growable: false),
      );
    }

    final existingBudgetKeys = budgetBox.values
        .map((b) => '${b.category}|${b.month}|${b.year}')
        .toSet();
    for (final budget in payload.budgets) {
      final key = '${budget.category}|${budget.month}|${budget.year}';
      if (existingBudgetKeys.contains(key)) {
        skipped++;
        continue;
      }
      await budgetBox.add(BackupCodec.cloneBudget(budget));
      existingBudgetKeys.add(key);
      budgetsAdded++;
    }

    final existingExpenseCounts = <String, int>{};
    for (final e in expenseBox.values) {
      final key = BackupCodec.expenseSignature(e);
      existingExpenseCounts[key] = (existingExpenseCounts[key] ?? 0) + 1;
    }
    final seenInPayloadCounts = <String, int>{};
    for (final expense in payload.expenses) {
      final key = BackupCodec.expenseSignature(expense);
      final seen = (seenInPayloadCounts[key] ?? 0) + 1;
      seenInPayloadCounts[key] = seen;
      if (seen <= (existingExpenseCounts[key] ?? 0)) {
        skipped++;
        continue;
      }
      await expenseBox.add(BackupCodec.cloneExpense(expense));
      expensesAdded++;
    }

    return RestoreResult(
      mode: RestoreMode.merge,
      accountsAdded: accountsAdded,
      categoriesAdded: categoriesAdded,
      budgetsAdded: budgetsAdded,
      expensesAdded: expensesAdded,
      skippedDuplicates: skipped,
    );
  }

  static Future<void> _rollback(BackupPayload snapshot) async {
    try {
      await _applyReplace(snapshot);
    } catch (_) {
      // Best-effort rollback để giữ dữ liệu ổn định nhất có thể.
    }
  }
}
