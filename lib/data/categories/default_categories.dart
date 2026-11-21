import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import 'category_colors.dart';
import 'category_icons.dart';

class DefaultCategories {
  static List<CategoryModel> get expenseCategories => [
    _expense(0, 'Mua sắm', Icons.shopping_cart_outlined, 5),
    _expense(1, 'Đồ ăn', Icons.restaurant_outlined, 9),
    _expense(2, 'Điện thoại', Icons.phone_android_outlined, 14),
    _expense(3, 'Giải trí', Icons.sports_esports_outlined, 8),
    _expense(4, 'Giáo dục', Icons.school_outlined, 3),
    _expense(5, 'Làm đẹp', Icons.content_cut, 0),
    _expense(6, 'Thể thao', Icons.directions_run, 14),
    _expense(7, 'Giao lưu', Icons.people_outline, 11),
    _expense(8, 'Đi lại', Icons.directions_bus_outlined, 2),
    _expense(9, 'Quần áo', Icons.checkroom, 4),
    _expense(10, 'Ô tô', Icons.directions_car_outlined, 10),
    _expense(11, 'Rượu', Icons.wine_bar_outlined, 1),
    _expense(12, 'Thuốc lá', Icons.smoking_rooms, 7),
    _expense(13, 'Thiết bị điện tử', Icons.computer_outlined, 12),
    _expense(14, 'Du lịch', Icons.flight_outlined, 13),
    _expense(15, 'Sức khỏe', Icons.monitor_heart_outlined, 6),
    _expense(16, 'Thú cưng', Icons.pets_outlined, 9),
    _expense(17, 'Sửa chữa', Icons.build_outlined, 3),
    _expense(18, 'Nhà ở', Icons.home_outlined, 14),
    _expense(19, 'Nhà', Icons.weekend_outlined, 10),
    _expense(20, 'Quà tặng', Icons.card_giftcard, 13),
    _expense(21, 'Quyên góp', Icons.volunteer_activism_outlined, 0),
    _expense(22, 'Vé số', Icons.casino_outlined, 5),
    _expense(23, 'Ăn vặt', Icons.fastfood_outlined, 4),
    _expense(24, 'Trẻ em', Icons.child_care, 11),
    _expense(25, 'Rau quả', Icons.eco_outlined, 8),
    _expense(26, 'Hoa quả', Icons.local_florist_outlined, 6),
  ];

  static List<CategoryModel> get incomeCategories => [
    _income(0, 'Lương', Icons.payments_outlined, 5),
    _income(1, 'Thưởng', Icons.card_giftcard, 14),
    _income(2, 'Phụ cấp', Icons.account_balance_wallet_outlined, 9),
    _income(3, 'Kinh doanh', Icons.point_of_sale_outlined, 3),
    _income(4, 'Đầu tư', Icons.bar_chart, 12),
    _income(5, 'Tiền lãi', Icons.paid_outlined, 7),
    _income(6, 'Tiền được tặng', Icons.redeem, 0),
    _income(7, 'Trợ cấp', Icons.volunteer_activism_outlined, 10),
    _income(8, 'Thu nhập khác', Icons.account_balance_outlined, 13),
  ];

  static List<CategoryModel> get all => [
    ...expenseCategories,
    ...incomeCategories,
  ];

  static CategoryModel _expense(
    int order,
    String name,
    IconData icon,
    int colorIndex,
  ) => CategoryModel(
    id: 'expense_$order',
    name: name,
    type: CategoryType.expense,
    iconId: CategoryIcons.idFor(icon),
    colorHex: CategoryColors.allColors[colorIndex].hex,
    sortOrder: order,
    isDefault: true,
  );

  static CategoryModel _income(
    int order,
    String name,
    IconData icon,
    int colorIndex,
  ) => CategoryModel(
    id: 'income_$order',
    name: name,
    type: CategoryType.income,
    iconId: CategoryIcons.idFor(icon),
    colorHex: CategoryColors.allColors[colorIndex].hex,
    sortOrder: order,
    isDefault: true,
  );
}
