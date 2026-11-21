import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/category_model.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/hive_service.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('category-find-');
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

  test('A-03/A-04: tra danh mục theo categoryId giữ đúng tên/icon sau khi đổi tên', () async {
    final food = CategoryService.ofType(false).first;
    final renamed = food.copyWith(name: 'Ăn uống mới');
    await CategoryService.save(renamed);

    final found = CategoryService.find(
      id: food.id,
      name: food.name,
      isIncome: false,
    );
    expect(found, isNotNull);
    expect(found!.id, food.id);
    expect(found.name, 'Ăn uống mới');
    expect(found.iconId, renamed.iconId);
  });

  test('A-03: fallback theo tên cho giao dịch cũ không có categoryId', () {
    final food = CategoryService.ofType(false).first;
    final found = CategoryService.find(
      id: '',
      name: food.name,
      isIncome: false,
    );
    expect(found, isNotNull);
    expect(found!.id, food.id);
  });

  test('A-03: danh mục người dùng tự tạo tra được đúng icon và màu', () async {
    final custom = CategoryModel(
      id: 'custom-cat-1',
      name: 'Cà phê sáng',
      type: CategoryType.expense,
      iconId: CategoryService.ofType(false).first.iconId,
      colorHex: '#FF7043',
      sortOrder: 99,
      isDefault: false,
    );
    await CategoryService.save(custom);

    final found = CategoryService.find(id: 'custom-cat-1', isIncome: false);
    expect(found, isNotNull);
    expect(found!.name, 'Cà phê sáng');
    expect(found.colorHex, '#FF7043');
  });
}
