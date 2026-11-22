import 'dart:convert';
import 'dart:typed_data';

import '../models/account.dart';
import '../models/budget.dart';
import '../models/category_model.dart';
import '../models/expense.dart';
import 'backup_service.dart';

/// Chịu trách nhiệm encode, decode, xác thực JSON và clone model cho [BackupService].
class BackupCodec {
  BackupCodec._();

  static Map<String, dynamic> toMap({
    required DateTime exportedAt,
    required Iterable<Account> accounts,
    required Iterable<CategoryModel> categories,
    required Iterable<Budget> budgets,
    required Iterable<Expense> expenses,
  }) => <String, dynamic>{
    'schemaVersion': BackupService.currentSchemaVersion,
    'app': BackupService.appIdentifier,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'amountRepresentation': BackupService.currentAmountRepresentation,
    'data': <String, dynamic>{
      'accounts': accounts.map(_accountToMap).toList(growable: false),
      'categories': categories.map((c) => c.toMap()).toList(growable: false),
      'budgets': budgets.map(_budgetToMap).toList(growable: false),
      'expenses': expenses.map(_expenseToMap).toList(growable: false),
    },
  };

  static String encode({
    required DateTime exportedAt,
    required Iterable<Account> accounts,
    required Iterable<CategoryModel> categories,
    required Iterable<Budget> budgets,
    required Iterable<Expense> expenses,
  }) {
    final map = toMap(
      exportedAt: exportedAt,
      accounts: accounts,
      categories: categories,
      budgets: budgets,
      expenses: expenses,
    );
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  static BackupPayload decodeBytes(Uint8List bytes, {String? fileName}) {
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
    return decodeJson(jsonText);
  }

  static BackupPayload decodeJson(String jsonText) {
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
    if (versionRaw > BackupService.maxSupportedSchemaVersion) {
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
        : BackupService.currentAmountRepresentation;

    return BackupPayload(
      schemaVersion: versionRaw,
      exportedAt: exportedAt,
      amountRepresentation: amountRep,
      accounts: [
        for (var i = 0; i < accountsRaw.length; i++)
          _accountFromMap(_requireMap(accountsRaw[i], 'accounts[$i]')),
      ],
      categories: [
        for (var i = 0; i < categoriesRaw.length; i++)
          _categoryFromMap(_requireMap(categoriesRaw[i], 'categories[$i]'), i),
      ],
      budgets: [
        for (var i = 0; i < budgetsRaw.length; i++)
          _budgetFromMap(_requireMap(budgetsRaw[i], 'budgets[$i]')),
      ],
      expenses: [
        for (var i = 0; i < expensesRaw.length; i++)
          _expenseFromMap(_requireMap(expensesRaw[i], 'expenses[$i]')),
      ],
    );
  }

  static String expenseSignature(Expense e) => [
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

  static Account cloneAccount(Account a) => Account(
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

  static Budget cloneBudget(Budget b) => Budget(
    id: b.id,
    category: b.category,
    amountLimit: b.amountLimit,
    month: b.month,
    year: b.year,
  );

  static Expense cloneExpense(Expense e) => Expense(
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
}
