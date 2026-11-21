import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/category_model.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/backup_service.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/hive_service.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('backup-service-');
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AccountAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    await Hive.openBox<Expense>(HiveService.boxName);
    await Hive.openBox<Account>('account_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
    await CategoryService.initialize();
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  Future<void> seedSampleData() async {
    await HiveService.getAccountBox().addAll([
      Account(
        id: 'acc-vnd',
        name: 'Tiền mặt',
        type: 'Tiền mặt',
        currencyCode: 'VND',
        currencyName: 'Việt Nam Đồng',
        currencySymbol: '₫',
        balance: 2500000,
        iconCode: Icons.wallet.codePoint,
        note: 'Ví chính',
        pinned: true,
      ),
      Account(
        id: 'acc-usd',
        name: 'Ví USD',
        type: 'Tài khoản ảo',
        currencyCode: 'USD',
        currencyName: 'Đô la Mỹ',
        currencySymbol: '\$',
        balance: 125.5,
        iconCode: Icons.account_balance.codePoint,
      ),
    ]);

    await CategoryService.save(
      CategoryModel(
        id: 'cat-custom',
        name: 'Cà phê đặc biệt',
        type: CategoryType.expense,
        iconId: CategoryService.ofType(false).first.iconId,
        colorHex: '#FF7043',
        sortOrder: 99,
        isDefault: false,
      ),
    );

    await HiveService.getBudgetBox().add(
      Budget(
        id: 'b-1',
        category: '__monthly__',
        amountLimit: 5000000,
        month: 4,
        year: 2026,
      ),
    );

    await HiveService.getBox().addAll([
      Expense(
        title: 'Cà phê đặc biệt',
        amount: 45000,
        category: 'Cà phê đặc biệt',
        categoryId: 'cat-custom',
        date: DateTime(2026, 4, 10, 8, 30),
        isIncome: false,
        note: 'Sáng thứ 6',
        accountId: 'acc-vnd',
        accountName: 'Tiền mặt',
        accountCurrencyCode: 'VND',
      ),
      Expense(
        title: 'Chuyển khoản',
        amount: 12.5,
        category: 'Chuyển khoản',
        date: DateTime(2026, 4, 11, 14, 0),
        isIncome: false,
        transactionType: 'transfer',
        accountId: 'acc-usd',
        accountName: 'Ví USD',
        accountCurrencyCode: 'USD',
        transferToAccountId: 'acc-vnd',
        transferToAccountName: 'Tiền mặt',
        transferToAmount: 312500,
        transferToCurrencyCode: 'VND',
      ),
    ]);
  }

  test('round-trip: xuất rồi nhập chế độ Thay thế ra dữ liệu y hệt', () async {
    await seedSampleData();
    final exportedJson = BackupService.exportJsonString();

    // Không chứa hash PIN
    expect(exportedJson.contains('pin_hash'), isFalse);
    expect(exportedJson.contains('"schemaVersion": 1'), isTrue);

    // Xóa sạch rồi khôi phục lại
    await HiveService.getAccountBox().clear();
    await HiveService.getBudgetBox().clear();
    await HiveService.getBox().clear();

    final payload = BackupService.parseAndValidateJson(exportedJson);
    final result = await BackupService.restore(
      payload,
      mode: RestoreMode.replace,
    );

    expect(result.accountsAdded, 2);
    expect(result.budgetsAdded, 1);
    expect(result.expensesAdded, 2);

    final accounts = HiveService.getAccountBox().values.toList();
    expect(accounts.length, 2);
    expect(accounts[0].note, 'Ví chính');
    expect(accounts[1].balance, 125.5);

    final expenses = HiveService.getBox().values.toList();
    expect(expenses.length, 2);
    expect(expenses[0].categoryId, 'cat-custom');
    expect(expenses[1].isTransfer, isTrue);
    expect(expenses[1].amount, 12.5);
    expect(expenses[1].transferToAmount, 312500);

    expect(
      CategoryService.find(id: 'cat-custom', isIncome: false)?.name,
      'Cà phê đặc biệt',
    );
  });

  test('file hỏng hoặc không phải .json bị từ chối và không đụng dữ liệu cũ', () async {
    await seedSampleData();
    final beforeCount = HiveService.getBox().length;

    expect(
      () => BackupService.parseAndValidateBytes(
        Uint8List.fromList(utf8.encode('{}')),
        fileName: 'backup.txt',
      ),
      throwsA(isA<BackupValidationException>()),
    );

    expect(
      () => BackupService.parseAndValidateJson('{not valid json'),
      throwsA(isA<BackupValidationException>()),
    );

    expect(
      () => BackupService.parseAndValidateJson('{"schemaVersion": 1}'),
      throwsA(isA<BackupValidationException>()),
    );

    expect(
      () => BackupService.parseAndValidateBytes(Uint8List(0), fileName: 'a.json'),
      throwsA(isA<BackupValidationException>()),
    );

    expect(HiveService.getBox().length, beforeCount);
  });

  test('schemaVersion mới hơn hoặc không hợp lệ bị từ chối an toàn', () async {
    await seedSampleData();
    final exported = jsonDecode(BackupService.exportJsonString())
        as Map<String, dynamic>;

    exported['schemaVersion'] = 99;
    expect(
      () => BackupService.parseAndValidateJson(jsonEncode(exported)),
      throwsA(
        isA<BackupValidationException>().having(
          (e) => e.message,
          'message',
          contains('v99'),
        ),
      ),
    );

    exported['schemaVersion'] = 0;
    expect(
      () => BackupService.parseAndValidateJson(jsonEncode(exported)),
      throwsA(isA<BackupValidationException>()),
    );

    exported.remove('schemaVersion');
    expect(
      () => BackupService.parseAndValidateJson(jsonEncode(exported)),
      throwsA(isA<BackupValidationException>()),
    );
  });

  test('chế độ Gộp không nhân đôi giao dịch/tài khoản/ngân sách trùng', () async {
    await seedSampleData();
    final exportedJson = BackupService.exportJsonString();

    // Nhập lại CHÍNH file đó ở chế độ Gộp -> không thêm trùng mục nào
    final payload1 = BackupService.parseAndValidateJson(exportedJson);
    final result1 = await BackupService.restore(
      payload1,
      mode: RestoreMode.merge,
    );
    expect(result1.accountsAdded, 0);
    expect(result1.categoriesAdded, 0);
    expect(result1.budgetsAdded, 0);
    expect(result1.expensesAdded, 0);
    expect(result1.skippedDuplicates, greaterThan(0));
    expect(HiveService.getBox().length, 2);

    // Thêm 1 giao dịch mới vào payload rồi Gộp -> chỉ thêm đúng 1 giao dịch mới
    final map = jsonDecode(exportedJson) as Map<String, dynamic>;
    final data = map['data'] as Map<String, dynamic>;
    (data['expenses'] as List).add(<String, dynamic>{
      'title': 'Ăn trưa',
      'amount': 55000,
      'category': 'Đồ ăn',
      'date': DateTime(2026, 4, 12, 12, 0).toIso8601String(),
      'isIncome': false,
      'note': '',
      'accountName': 'Tiền mặt',
      'categoryId': '',
      'transactionType': 'expense',
      'accountId': 'acc-vnd',
      'transferToAccountId': '',
      'transferToAccountName': '',
      'transferToAmount': 0,
      'accountCurrencyCode': 'VND',
      'transferToCurrencyCode': '',
    });

    final payload2 = BackupService.parseAndValidateJson(jsonEncode(map));
    final result2 = await BackupService.restore(
      payload2,
      mode: RestoreMode.merge,
    );
    expect(result2.expensesAdded, 1);
    expect(HiveService.getBox().length, 3);
  });

  test('chế độ Thay thế tự động tạo bản sao lưu trước khi ghi', () async {
    await seedSampleData();
    final originalExpenseCount = HiveService.getBox().length;

    // Tạo payload chỉ có 1 giao dịch khác
    final emptyPayload = BackupPayload(
      schemaVersion: 1,
      exportedAt: DateTime.now().toUtc(),
      amountRepresentation: BackupService.currentAmountRepresentation,
      accounts: const [],
      categories: CategoryService.all,
      budgets: const [],
      expenses: [
        Expense(
          title: 'Giao dịch mới',
          amount: 10000,
          category: 'Đồ ăn',
          date: DateTime(2026, 5, 1),
          isIncome: false,
        ),
      ],
    );

    await BackupService.restore(emptyPayload, mode: RestoreMode.replace);

    expect(HiveService.getBox().length, 1);
    expect(HiveService.getBox().values.single.title, 'Giao dịch mới');

    // Bản sao lưu tự động trước khi thay thế phải tồn tại và chứa dữ liệu gốc
    final autoBackup = HiveService.settings.get(
      BackupService.autoBackupBeforeReplaceKey,
    );
    expect(autoBackup, isA<String>());
    final autoParsed = BackupService.parseAndValidateJson(autoBackup as String);
    expect(autoParsed.expenses.length, originalExpenseCount);
    expect(autoParsed.accounts.length, 2);
  });
}
