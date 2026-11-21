import '../data/categories/category_icons.dart';
import '../data/categories/category_colors.dart';

enum CategoryType { expense, income }

class CategoryModel {
  final String id;
  final String name;
  final CategoryType type;
  final String iconId;
  final String colorHex;
  final int sortOrder;
  final bool isDefault;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconId,
    required this.colorHex,
    required this.sortOrder,
    this.isDefault = false,
  });

  bool get isIncome => type == CategoryType.income;
  int get icon => CategoryIcons.getIcon(iconId).codePoint;
  int get color => CategoryColors.getColor(colorHex).toARGB32();

  factory CategoryModel.fromMap(Map value, {int fallbackOrder = 0}) {
    final typeValue = value['type'];
    final income = typeValue == 'income' || value['isIncome'] == true;
    final legacyIcon = value['icon'];
    final iconId =
        value['iconId'] as String? ??
        (legacyIcon is int
            ? CategoryIcons.idForCodePoint(legacyIcon)
            : CategoryIcons.defaultIconId);
    final legacyColor = value['color'];
    final colorHex =
        value['colorHex'] as String? ??
        (legacyColor is int
            ? CategoryColors.toHex(legacyColor)
            : CategoryColors.allColors.first.hex);
    return CategoryModel(
      id: value['id'] as String? ?? 'legacy_${value['name']}_$fallbackOrder',
      name: value['name'] as String? ?? 'Danh mục',
      type: income ? CategoryType.income : CategoryType.expense,
      iconId: iconId,
      colorHex: colorHex,
      sortOrder: value['sortOrder'] as int? ?? fallbackOrder,
      isDefault: value['isDefault'] as bool? ?? false,
    );
  }

  Map<String, Object> toMap() => {
    'id': id,
    'name': name,
    'type': type.name,
    'iconId': iconId,
    'colorHex': colorHex,
    'sortOrder': sortOrder,
    'isDefault': isDefault,
  };

  CategoryModel copyWith({
    String? id,
    String? name,
    CategoryType? type,
    String? iconId,
    String? colorHex,
    int? sortOrder,
    bool? isDefault,
  }) => CategoryModel(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    iconId: iconId ?? this.iconId,
    colorHex: colorHex ?? this.colorHex,
    sortOrder: sortOrder ?? this.sortOrder,
    isDefault: isDefault ?? this.isDefault,
  );
}
