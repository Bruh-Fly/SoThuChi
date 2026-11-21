import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/data/categories/category_colors.dart';
import 'package:money_checker/data/categories/category_icons.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/category_model.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/repositories/category_repository.dart';

void main() {
  late Directory hiveDirectory;
  late CategoryRepository repository;

  setUp(() async {
    hiveDirectory = await Directory.systemTemp.createTemp('category_test_');
    Hive.init(hiveDirectory.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    await Hive.openBox<Expense>('expense_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
    repository = CategoryRepository();
    await repository.initialize();
  });

  tearDown(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  CategoryModel custom({
    String id = 'custom_food',
    String name = 'Ăn khuya',
    CategoryType type = CategoryType.expense,
    String? iconId,
    String colorHex = '#FF25C99A',
  }) => CategoryModel(
    id: id,
    name: name,
    type: type,
    iconId: iconId ?? CategoryIcons.defaultIconId,
    colorHex: colorHex,
    sortOrder: 0,
  );

  test('cài đặt mặc định đủ và chỉ khởi tạo một lần', () async {
    final expenses = repository
        .getAll()
        .where((category) => category.type == CategoryType.expense)
        .toList();
    final incomes = repository
        .getAll()
        .where((category) => category.type == CategoryType.income)
        .toList();
    expect(expenses, hasLength(27));
    expect(incomes, hasLength(9));
    expect(expenses.first.isDefault, isTrue);

    await Hive.box<dynamic>('app_settings').put('sentinel', true);
    await repository.initialize();
    expect(Hive.box<dynamic>('app_settings').get('sentinel'), isTrue);
    expect(repository.getAll(), hasLength(36));
  });

  test('thêm, lưu bền vững, rồi tải lại danh mục', () async {
    final category = custom(
      iconId: CategoryIcons.idFor(Icons.local_cafe_outlined),
    );
    await repository.save(category);
    expect(repository.getAll().any((item) => item.id == category.id), isTrue);

    await Hive.close();
    Hive.init(hiveDirectory.path);
    await Hive.openBox<Expense>('expense_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
    repository = CategoryRepository();
    await repository.initialize();

    final restored = repository.getAll().singleWhere(
      (item) => item.id == category.id,
    );
    expect(restored.name, category.name);
    expect(restored.iconId, category.iconId);
    expect(restored.colorHex, category.colorHex);
  });

  test('tên trùng bị chặn trong cùng loại nhưng cho phép khác loại', () async {
    await repository.save(custom());
    await expectLater(
      repository.save(custom(id: 'another', name: ' ăn khuya ')),
      throwsArgumentError,
    );
    await repository.save(
      custom(id: 'income_custom', name: 'Ăn khuya', type: CategoryType.income),
    );
    expect(
      repository.getAll().where((item) => item.name == 'Ăn khuya'),
      hasLength(2),
    );
  });

  test(
    'sửa tên, icon và màu giữ ID giao dịch và cập nhật giao dịch cũ',
    () async {
      final original = custom();
      await repository.save(original);
      final expense = Expense(
        title: original.name,
        amount: 125000,
        category: original.name,
        categoryId: original.id,
        date: DateTime(2026, 11, 1),
        isIncome: false,
      );
      await Hive.box<Expense>('expense_box').add(expense);

      final edited = original.copyWith(
        name: 'Bữa khuya',
        iconId: CategoryIcons.idFor(Icons.restaurant_outlined),
        colorHex: '#FFFF686B',
      );
      await repository.save(edited);

      final savedExpense = Hive.box<Expense>('expense_box').getAt(0)!;
      expect(savedExpense.categoryId, original.id);
      expect(savedExpense.category, 'Bữa khuya');
      expect(savedExpense.title, 'Bữa khuya');
      expect(
        repository
            .getAll()
            .singleWhere((item) => item.id == original.id)
            .iconId,
        edited.iconId,
      );
    },
  );

  test('xóa danh mục không xóa giao dịch lịch sử', () async {
    final category = custom();
    await repository.save(category);
    await Hive.box<Expense>('expense_box').add(
      Expense(
        title: category.name,
        amount: 80000,
        category: category.name,
        categoryId: category.id,
        date: DateTime(2026, 11, 2),
        isIncome: false,
      ),
    );

    await repository.remove(category.id);

    expect(repository.getAll().any((item) => item.id == category.id), isFalse);
    expect(Hive.box<Expense>('expense_box').length, 1);
    expect(Hive.box<Expense>('expense_box').getAt(0)!.category, category.name);
  });

  test('sắp xếp cập nhật thứ tự của riêng loại danh mục', () async {
    final before = repository
        .getAll()
        .where((category) => category.type == CategoryType.expense)
        .toList();
    await repository.reorder(CategoryType.expense, 0, 3);
    final after = repository
        .getAll()
        .where((category) => category.type == CategoryType.expense)
        .toList();
    expect(after[2].id, before.first.id);
    expect(after.map((item) => item.sortOrder), List.generate(27, (i) => i));
    expect(
      repository.getAll().where((category) => category.isIncome),
      hasLength(9),
    );
  });

  test(
    'di chuyển tên danh mục cũ sang bản mặc định mới mà không mất style',
    () async {
      await Hive.box<dynamic>('app_settings').put('categories', [
        {
          'name': 'Sắc đẹp',
          'icon': Icons.spa_outlined.codePoint,
          'color': 0xff123456,
        },
      ]);
      await Hive.box<dynamic>(
        'app_settings',
      ).delete(CategoryRepository.storageKey);
      await repository.initialize();

      final migrated = repository.getAll().singleWhere(
        (item) => item.id == 'expense_5',
      );
      expect(migrated.name, 'Làm đẹp');
      expect(migrated.iconId, CategoryIcons.idFor(Icons.spa_outlined));
      expect(migrated.colorHex, CategoryColors.toHex(0xff123456));
    },
  );
}
