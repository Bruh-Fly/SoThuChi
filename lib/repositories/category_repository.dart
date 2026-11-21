import '../data/categories/default_categories.dart';
import '../models/category_model.dart';
import '../services/hive_service.dart';

class CategoryRepository {
  static const storageKey = 'categories_v2';

  Future<void> initialize() async {
    final stored = HiveService.settings.get(storageKey);
    if (stored is List) {
      final migrated = [
        for (var i = 0; i < stored.length; i++)
          CategoryModel.fromMap(stored[i] as Map, fallbackOrder: i),
      ];
      final needsMigration = stored.any(
        (value) =>
            value is! Map ||
            value['iconId'] is! String ||
            value['colorHex'] is! String ||
            value['type'] is! String ||
            value['sortOrder'] is! int ||
            value['isDefault'] is! bool,
      );
      if (needsMigration) await _write(migrated);
      return;
    }

    final categories = DefaultCategories.all;
    final legacy = HiveService.settings.get('categories');
    if (legacy is List) {
      for (var i = 0; i < legacy.length; i++) {
        final old = legacy[i] as Map;
        final oldCategory = CategoryModel.fromMap(old, fallbackOrder: i);
        final normalizedName = switch (oldCategory.name) {
          'Sắc đẹp' => 'Làm đẹp',
          'Xã hội' => 'Giao lưu',
          _ => oldCategory.name,
        };
        final index = categories.indexWhere(
          (category) =>
              category.type == CategoryType.expense &&
              category.name.toLowerCase() == normalizedName.toLowerCase(),
        );
        if (index >= 0) {
          categories[index] = categories[index].copyWith(
            iconId: oldCategory.iconId,
            colorHex: oldCategory.colorHex,
          );
        } else if (!categories.any(
          (category) =>
              category.type == CategoryType.expense &&
              category.name.toLowerCase() == normalizedName.toLowerCase(),
        )) {
          categories.add(
            oldCategory.copyWith(
              id: 'legacy_expense_$i',
              name: normalizedName,
              type: CategoryType.expense,
              sortOrder: categories.where((c) => !c.isIncome).length,
              isDefault: false,
            ),
          );
        }
      }
    }
    await _write(categories);
  }

  List<CategoryModel> getAll() {
    final stored = HiveService.settings.get(storageKey);
    if (stored is! List) return DefaultCategories.all;
    final categories = [
      for (var i = 0; i < stored.length; i++)
        CategoryModel.fromMap(stored[i] as Map, fallbackOrder: i),
    ];
    categories.sort((a, b) {
      final typeOrder = a.type.index.compareTo(b.type.index);
      return typeOrder != 0 ? typeOrder : a.sortOrder.compareTo(b.sortOrder);
    });
    return categories;
  }

  Future<void> save(CategoryModel category) async {
    final categories = getAll();
    final oldIndex = categories.indexWhere((item) => item.id == category.id);
    final old = oldIndex < 0 ? null : categories[oldIndex];
    if (categories.any(
      (item) =>
          item.id != category.id &&
          item.type == category.type &&
          item.name.trim().toLowerCase() == category.name.trim().toLowerCase(),
    )) {
      throw ArgumentError('Tên danh mục đã tồn tại trong loại này.');
    }

    if (old != null && old.type != category.type && _isUsed(old)) {
      throw ArgumentError(
        'Danh mục đã có giao dịch nên không thể đổi loại. Giao dịch cũ vẫn được giữ nguyên.',
      );
    }

    if (old == null) {
      final order = categories
          .where((item) => item.type == category.type)
          .fold<int>(
            0,
            (max, item) => item.sortOrder >= max ? item.sortOrder + 1 : max,
          );
      categories.add(category.copyWith(sortOrder: order, isDefault: false));
    } else {
      final next = category.copyWith(
        sortOrder: old.type == category.type
            ? old.sortOrder
            : categories
                  .where((item) => item.type == category.type)
                  .fold<int>(
                    0,
                    (max, item) =>
                        item.sortOrder >= max ? item.sortOrder + 1 : max,
                  ),
        isDefault: old.isDefault,
      );
      await _updateReferences(old, next);
      categories[oldIndex] = next;
    }
    await _write(categories);
  }

  Future<void> remove(String id) async {
    final categories = getAll();
    CategoryModel? category;
    for (final item in categories) {
      if (item.id == id) {
        category = item;
        break;
      }
    }
    if (category == null) return;
    // Transactions retain their category id and text snapshot for history.
    categories.removeWhere((item) => item.id == id);
    await _write(_renumber(categories, category.type));
  }

  Future<void> reorder(CategoryType type, int oldIndex, int newIndex) async {
    final all = getAll();
    final subset = all.where((item) => item.type == type).toList();
    if (oldIndex < 0 || oldIndex >= subset.length) return;
    if (newIndex > oldIndex) newIndex--;
    newIndex = newIndex.clamp(0, subset.length - 1).toInt();
    final moved = subset.removeAt(oldIndex);
    subset.insert(newIndex, moved);
    final ordered = [
      for (var i = 0; i < subset.length; i++) subset[i].copyWith(sortOrder: i),
    ];
    var next = 0;
    await _write([
      for (final item in all) item.type == type ? ordered[next++] : item,
    ]);
  }

  bool _isUsed(CategoryModel category) => HiveService.getBox().values.any(
    (expense) =>
        expense.categoryId == category.id ||
        (expense.categoryId.isEmpty &&
            expense.isIncome == category.isIncome &&
            (expense.category == category.name ||
                (category.id == 'expense_5' && expense.category == 'Sắc đẹp') ||
                (category.id == 'expense_7' && expense.category == 'Xã hội'))),
  );

  Future<void> _updateReferences(
    CategoryModel old,
    CategoryModel updated,
  ) async {
    for (final expense in HiveService.getBox().values.toList()) {
      if (expense.categoryId == old.id ||
          (expense.categoryId.isEmpty &&
              expense.isIncome == old.isIncome &&
              (expense.category == old.name ||
                  (old.id == 'expense_5' && expense.category == 'Sắc đẹp') ||
                  (old.id == 'expense_7' && expense.category == 'Xã hội')))) {
        if (expense.title == expense.category) expense.title = updated.name;
        expense.category = updated.name;
        expense.categoryId = updated.id;
        await expense.save();
      }
    }
    for (final budget in HiveService.getBudgetBox().values.toList()) {
      if (old.type == CategoryType.expense && budget.category == old.name) {
        budget.category = updated.name;
        await budget.save();
      }
    }
  }

  List<CategoryModel> _renumber(
    List<CategoryModel> categories,
    CategoryType type,
  ) {
    final subset = categories.where((item) => item.type == type).toList();
    var index = 0;
    return [
      for (final item in categories)
        item.type == type ? subset[index].copyWith(sortOrder: index++) : item,
    ];
  }

  Future<void> _write(List<CategoryModel> categories) => HiveService.settings
      .put(storageKey, categories.map((item) => item.toMap()).toList());
}
