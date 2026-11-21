import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import 'hive_service.dart';

class CategoryService {
  CategoryService._();
  static final CategoryRepository _repository = CategoryRepository();
  static const storageKey = CategoryRepository.storageKey;

  static ValueListenable<Box<dynamic>> get listenable =>
      HiveService.settings.listenable(keys: [storageKey]);
  static List<CategoryModel> get all => _repository.getAll();
  static List<CategoryModel> ofType(bool income) => all
      .where((category) => category.isIncome == income)
      .toList(growable: false);
  static List<CategoryModel> of(CategoryType type) =>
      all.where((category) => category.type == type).toList(growable: false);

  /// Tra cứu danh mục ưu tiên theo [id], fallback theo [name] cho dữ liệu cũ.
  static CategoryModel? find({String? id, String? name, bool? isIncome}) {
    final categories = all;
    if (id != null && id.isNotEmpty) {
      for (final category in categories) {
        if (category.id == id) return category;
      }
    }
    if (name != null && name.trim().isNotEmpty) {
      final normalized = name.trim().toLowerCase();
      for (final category in categories) {
        if ((isIncome == null || category.isIncome == isIncome) &&
            category.name.trim().toLowerCase() == normalized) {
          return category;
        }
      }
      if (isIncome != null) {
        for (final category in categories) {
          if (category.name.trim().toLowerCase() == normalized) {
            return category;
          }
        }
      }
    }
    return null;
  }

  static Future<void> initialize() => _repository.initialize();
  static Future<void> save(CategoryModel category) =>
      _repository.save(category);
  static Future<void> remove(String id) => _repository.remove(id);
  static Future<void> reorder(bool income, int oldIndex, int newIndex) =>
      _repository.reorder(
        income ? CategoryType.income : CategoryType.expense,
        oldIndex,
        newIndex,
      );
  static String newId() => List.generate(
    16,
    (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
