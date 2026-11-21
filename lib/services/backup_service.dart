import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../models/account.dart';
import '../models/budget.dart';
import '../models/category_model.dart';
import '../models/expense.dart';
import '../repositories/category_repository.dart';
import 'category_service.dart';
import 'hive_service.dart';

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

  /// Xuất toàn bộ dữ liệu hiện tại (accounts, categories, budgets, expenses) ra chuỗi JSON.
  static String exportJsonString({DateTime? now}) {
    final timestamp = (now ?? DateTime.now()).toUtc();
    final map = <String, dynamic>{
      'schemaVersion': currentSchemaVersion,
      'app': appIdentifier,
      'exportedAt': timestamp.toIso8601String(),
      'amountRepresentation': currentAmountRepresentation,
      'data': <String, dynamic>{
        'accounts': HiveService.getAccountBox().values
            .map(_accountToMap)
            .toList(growable: false),
        'categories': CategoryService.all
            .map((c) => c.toMap())
            .toList(growable: false),
        'budgets': HiveService.getBudgetBox().values
            .map(_budgetToMap)
            .toList(growable: false),
        'expenses': HiveService.getBox().values
            .map(_expenseToMap)
            .toList(growable: false),
      },
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Xuất file JSON và mở hộp thoại chia sẻ hệ thống, đồng thời ghi nhận thời gian sao lưu.
  static Future<void> exportAndShare() async {
    final now = DateTime.now();
    final jsonText = exportJsonString(now: now);
    final bytes = Uint8List.fromList(utf8.encode(jsonText));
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

  /// Mở trình chọn file hệ thống với `withData: true`, cho phép mọi loại file rồi tự kiểm tra `.json` và nội dung.
  /// Trả về `null` nếu người dùng hủy chọn file.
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

  /// Kiểm tra hợp lệ bytes của tệp sao lưu TRƯỚC khi ghi bất kỳ dữ liệu nào.
  static BackupPayload parseAndValidateBytes(
    Uint8List bytes, {
    String? fileName,
  }) {
    if (fileName != null &&
        fileName.trim().isNotEmpty &&
        !fileName.trim().toLowerCase().endsWith('.json')) {
      throw const BackupValidationException(
        'Vui lòng chọn tệp sao lưu có đuôi .json.',
      );
    }
    if (bytes.isEmpty) {
      throw const BackupValidationException('Tệp sao lưu trống.');
    }
    String jsonText;
    try {
      jsonText = utf8.decode(bytes);
    } on FormatException {
      throw const BackupValidationException(
        'Tệp không phải định dạng văn bản UTF-8/JSON hợp lệ.',
      );
    }
    return parseAndValidateJson(jsonText);
  }

  /// Phân tích và xác thực chặt chẽ chuỗi JSON sao lưu.
  static BackupPayload parseAndValidateJson(String jsonText) {
    dynamic decoded;
    try {
      decoded = jsonDecode(jsonText);
    } on FormatException {
      throw const BackupValidationException(
        'Tệp JSON bị hỏng hoặc sai cú pháp.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupValidationException(
        'Cấu trúc tệp sao lưu không hợp lệ.',
      );
    }

    final versionRaw = decoded['schemaVersion'];
    if (versionRaw is! int || versionRaw < 1) {
      throw const BackupValidationException(
        'Tệp sao lưu thiếu hoặc sai thông tin schemaVersion.',
      );
    }
    if (versionRaw > maxSupportedSchemaVersion) {
      throw BackupValidationException(
        'Tệp sao lưu thuộc phiên bản mới hơn (v$versionRaw). Vui lòng cập nhật ứng dụng trước khi khôi phục.',
      );
    }

    final dataRaw = decoded['data'];
    if (dataRaw is! Map<String, dynamic>) {
      throw const BackupValidationException(
        'Tệp sao lưu thiếu mục dữ liệu (data).',
      );
    }

    final accountsRaw = _requireList(dataRaw, 'accounts');
    final categoriesRaw = _requireList(dataRaw, 'categories');
    final budgetsRaw = _requireList(dataRaw, 'budgets');
    final expensesRaw = _requireList(dataRaw, 'expenses');

    final exportedAtRaw = decoded['exportedAt'];
    final exportedAt = exportedAtRaw is String
        ? (DateTime.tryParse(exportedAtRaw) ?? DateTime.now())
        : DateTime.now();

    final amountRepRaw = decoded['amountRepresentation'];
    final amountRep = amountRepRaw is String && amountRepRaw.isNotEmpty
        ? amountRepRaw
        : currentAmountRepresentation;

    final accounts = <Account>[
      for (var i = 0; i < accountsRaw.length; i++)
        _accountFromMap(_requireMap(accountsRaw[i], 'accounts[$i]')),
    ];
    final categories = <CategoryModel>[
      for (var i = 0; i < categoriesRaw.length; i++)
        _categoryFromMap(_requireMap(categoriesRaw[i], 'categories[$i]'), i),
    ];
    final budgets = <Budget>[
      for (var i = 0; i < budgetsRaw.length; i++)
        _budgetFromMap(_requireMap(budgetsRaw[i], 'budgets[$i]')),
    ];
    final expenses = <Expense>[
      for (var i = 0; i < expensesRaw.length; i++)
        _expenseFromMap(_requireMap(expensesRaw[i], 'expenses[$i]')),
    ];

    return BackupPayload(
      schemaVersion: versionRaw,
      exportedAt: exportedAt,
      amountRepresentation: amountRep,
      accounts: accounts,
      categories: categories,
      budgets: budgets,
      expenses: expenses,
    );
  }

  /// Khôi phục dữ liệu từ [payload] đã qua kiểm tra hợp lệ.
  /// - [RestoreMode.replace]: tự động sao lưu dữ liệu hiện tại trước khi ghi, có rollback nếu lỗi.
  /// - [RestoreMode.merge]: chỉ thêm mục chưa tồn tại, chống nhân đôi giao dịch trùng, có rollback nếu lỗi.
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
      if (mode == RestoreMode.replace) {
        return await _applyReplace(payload);
      } else {
        return await _applyMerge(payload);
      }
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
      await accountBox.add(_cloneAccount(account));
    }

    await HiveService.settings.put(
      CategoryRepository.storageKey,
      payload.categories.map((c) => c.toMap()).toList(growable: false),
    );

    await budgetBox.clear();
    for (final budget in payload.budgets) {
      await budgetBox.add(_cloneBudget(budget));
    }

    await expenseBox.clear();
    for (final expense in payload.expenses) {
      await expenseBox.add(_cloneExpense(expense));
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

    // 1. Gộp tài khoản theo id
    final existingAccountIds = accountBox.values.map((a) => a.id).toSet();
    for (final account in payload.accounts) {
      if (existingAccountIds.contains(account.id)) {
        skipped++;
        continue;
      }
      await accountBox.add(_cloneAccount(account));
      existingAccountIds.add(account.id);
      accountsAdded++;
    }

    // 2. Gộp danh mục theo id hoặc (type, name)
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

    // 3. Gộp ngân sách theo (category, month, year)
    final existingBudgetKeys = budgetBox.values
        .map((b) => '${b.category}|${b.month}|${b.year}')
        .toSet();
    for (final budget in payload.budgets) {
      final key = '${budget.category}|${budget.month}|${budget.year}';
      if (existingBudgetKeys.contains(key)) {
        skipped++;
        continue;
      }
      await budgetBox.add(_cloneBudget(budget));
      existingBudgetKeys.add(key);
      budgetsAdded++;
    }

    // 4. Gộp giao dịch theo chữ ký chống trùng (multiset để không nhân đôi khi nhập lại cùng file)
    final existingExpenseCounts = <String, int>{};
    for (final e in expenseBox.values) {
      final key = _expenseSignature(e);
      existingExpenseCounts[key] = (existingExpenseCounts[key] ?? 0) + 1;
    }
    final seenInPayloadCounts = <String, int>{};
    for (final expense in payload.expenses) {
      final key = _expenseSignature(expense);
      final seen = (seenInPayloadCounts[key] ?? 0) + 1;
      seenInPayloadCounts[key] = seen;
      final existingCount = existingExpenseCounts[key] ?? 0;
      if (seen <= existingCount) {
        skipped++;
        continue;
      }
      await expenseBox.add(_cloneExpense(expense));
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

  static String _expenseSignature(Expense e) => [
    e.date.toUtc().toIso8601String(),
    e.amount.toString(),
    e.isIncome ? '1' : '0',
    e.transactionType,
    e.title,
    e.category,
    e.categoryId,
    e.accountId,
    e.transferToAccountId,
    e.transferToAmount.toString(),
    e.accountCurrencyCode,
    e.transferToCurrencyCode,
    e.note,
  ].join('|');

  static List<dynamic> _requireList(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! List<dynamic>) {
      throw BackupValidationException(
        'Tệp sao lưu thiếu hoặc sai định dạng danh sách "$key".',
      );
    }
    return value;
  }

  static Map<String, dynamic> _requireMap(dynamic value, String label) {
    if (value is! Map<String, dynamic>) {
      throw BackupValidationException('Dữ liệu "$label" không hợp lệ.');
    }
    return value;
  }

  static String _requireString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw BackupValidationException('Trường "$key" không hợp lệ.');
    }
    return value;
  }

  static double _requireFiniteDouble(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! num || !value.toDouble().isFinite) {
      throw BackupValidationException('Trường số "$key" không hợp lệ.');
    }
    return value.toDouble();
  }

  static int _requireInt(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! int) {
      throw BackupValidationException('Trường số nguyên "$key" không hợp lệ.');
    }
    return value;
  }

  static Map<String, dynamic> _accountToMap(Account a) => <String, dynamic>{
    'id': a.id,
    'name': a.name,
    'type': a.type,
    'currencyCode': a.currencyCode,
    'currencyName': a.currencyName,
    'currencySymbol': a.currencySymbol,
    'balance': a.balance,
    'iconCode': a.iconCode,
    'includeInTotal': a.includeInTotal,
    'note': a.note,
    'isLiability': a.isLiability,
    'pinned': a.pinned,
  };

  static Account _accountFromMap(Map<String, dynamic> map) => Account(
    id: _requireString(map, 'id'),
    name: _requireString(map, 'name'),
    type: _requireString(map, 'type'),
    currencyCode: _requireString(map, 'currencyCode'),
    currencyName: (map['currencyName'] as String?) ?? '',
    currencySymbol: (map['currencySymbol'] as String?) ?? '',
    balance: _requireFiniteDouble(map, 'balance'),
    iconCode: _requireInt(map, 'iconCode'),
    includeInTotal: (map['includeInTotal'] as bool?) ?? true,
    note: (map['note'] as String?) ?? '',
    isLiability: (map['isLiability'] as bool?) ?? false,
    pinned: (map['pinned'] as bool?) ?? false,
  );

  static CategoryModel _categoryFromMap(
    Map<String, dynamic> map,
    int fallbackOrder,
  ) {
    if (map['id'] is! String || map['name'] is! String) {
      throw const BackupValidationException(
        'Dữ liệu danh mục thiếu id hoặc tên.',
      );
    }
    return CategoryModel.fromMap(map, fallbackOrder: fallbackOrder);
  }

  static Map<String, dynamic> _budgetToMap(Budget b) => <String, dynamic>{
    'id': b.id,
    'category': b.category,
    'amountLimit': b.amountLimit,
    'month': b.month,
    'year': b.year,
  };

  static Budget _budgetFromMap(Map<String, dynamic> map) {
    final month = _requireInt(map, 'month');
    final year = _requireInt(map, 'year');
    if (month < 1 || month > 12 || year < 1970 || year > 3000) {
      throw const BackupValidationException(
        'Tháng/năm ngân sách không hợp lệ.',
      );
    }
    return Budget(
      id: _requireString(map, 'id'),
      category: _requireString(map, 'category'),
      amountLimit: _requireFiniteDouble(map, 'amountLimit'),
      month: month,
      year: year,
    );
  }

  static Map<String, dynamic> _expenseToMap(Expense e) => <String, dynamic>{
    'title': e.title,
    'amount': e.amount,
    'category': e.category,
    'date': e.date.toIso8601String(),
    'isIncome': e.isIncome,
    'note': e.note,
    'accountName': e.accountName,
    'categoryId': e.categoryId,
    'transactionType': e.transactionType,
    'accountId': e.accountId,
    'transferToAccountId': e.transferToAccountId,
    'transferToAccountName': e.transferToAccountName,
    'transferToAmount': e.transferToAmount,
    'accountCurrencyCode': e.accountCurrencyCode,
    'transferToCurrencyCode': e.transferToCurrencyCode,
  };

  static Expense _expenseFromMap(Map<String, dynamic> map) {
    final dateStr = _requireString(map, 'date');
    final parsedDate = DateTime.tryParse(dateStr);
    if (parsedDate == null) {
      throw const BackupValidationException(
        'Ngày giao dịch trong tệp sao lưu không hợp lệ.',
      );
    }
    final isIncome = map['isIncome'];
    if (isIncome is! bool) {
      throw const BackupValidationException(
        'Trường isIncome trong giao dịch không hợp lệ.',
      );
    }
    return Expense(
      title: _requireString(map, 'title'),
      amount: _requireFiniteDouble(map, 'amount'),
      category: _requireString(map, 'category'),
      date: parsedDate,
      isIncome: isIncome,
      note: (map['note'] as String?) ?? '',
      accountName: (map['accountName'] as String?) ?? '',
      categoryId: (map['categoryId'] as String?) ?? '',
      transactionType: map['transactionType'] as String?,
      accountId: (map['accountId'] as String?) ?? '',
      transferToAccountId: (map['transferToAccountId'] as String?) ?? '',
      transferToAccountName: (map['transferToAccountName'] as String?) ?? '',
      transferToAmount: (map['transferToAmount'] is num)
          ? (map['transferToAmount'] as num).toDouble()
          : 0.0,
      accountCurrencyCode: (map['accountCurrencyCode'] as String?) ?? '',
      transferToCurrencyCode: (map['transferToCurrencyCode'] as String?) ?? '',
    );
  }

  static Account _cloneAccount(Account a) => Account(
    id: a.id,
    name: a.name,
    type: a.type,
    currencyCode: a.currencyCode,
    currencyName: a.currencyName,
    currencySymbol: a.currencySymbol,
    balance: a.balance,
    iconCode: a.iconCode,
    includeInTotal: a.includeInTotal,
    note: a.note,
    isLiability: a.isLiability,
    pinned: a.pinned,
  );

  static Budget _cloneBudget(Budget b) => Budget(
    id: b.id,
    category: b.category,
    amountLimit: b.amountLimit,
    month: b.month,
    year: b.year,
  );

  static Expense _cloneExpense(Expense e) => Expense(
    title: e.title,
    amount: e.amount,
    category: e.category,
    date: e.date,
    isIncome: e.isIncome,
    note: e.note,
    accountName: e.accountName,
    categoryId: e.categoryId,
    transactionType: e.transactionType,
    accountId: e.accountId,
    transferToAccountId: e.transferToAccountId,
    transferToAccountName: e.transferToAccountName,
    transferToAmount: e.transferToAmount,
    accountCurrencyCode: e.accountCurrencyCode,
    transferToCurrencyCode: e.transferToCurrencyCode,
  );
}
