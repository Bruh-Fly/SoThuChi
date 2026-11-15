import 'package:flutter/material.dart';

//Màu + icon danh mục dùng chung cho Chart / Report / Budget 
class CategoryStyle {
  CategoryStyle._();

  static const Color primaryYellow = Color(0xFFFFD740);

  static const List<String> expenseCategories = [
    'Mua sắm', 'Đồ ăn', 'Điện thoại', 'Giải trí', 'Giáo dục', 'Sắc đẹp',
    'Thể thao', 'Xã hội', 'Đi lại', 'Quần áo', 'Ô tô', 'Rượu',
    'Thuốc lá', 'Thiết bị điện tử', 'Du lịch', 'Sức khỏe',
  ];

  // Tên nhóm gộp các danh mục nhỏ trên biểu đồ
  static const String otherName = 'Khác';

  //Màu donut/legend theo THỨ HẠNG 
  static const List<Color> donutPalette = [
    Color(0xFFE0C25A), Color(0xFF41A9CB), Color(0xFFE8758A),
    Color(0xFF4DB6A0), Color(0xFF7CC06E), Color(0xFFB39DDB),
  ];
  static Color donutColor(int rank) => donutPalette[rank % donutPalette.length];

  //Màu icon/thanh của từng danh mục trong danh sách
  static const Map<String, Color> _colors = {
    'Mua sắm': Color(0xFFE3A935),
    'Đồ ăn': Color(0xFF2DCB9A),
    'Điện thoại': Color(0xFFF06C9B),
    'Giải trí': Color(0xFF3CC73C),
    'Giáo dục': Color(0xFFFF7A1F),
    'Sắc đẹp': Color(0xFFFF6B6B),
    'Thể thao': Color(0xFFB873E0),
    'Xã hội': Color(0xFF4BA9DC),
    'Đi lại': Color(0xFFD3958B),
    'Quần áo': Color(0xFFFFB37B),
    'Ô tô': Color(0xFF5CC2C9),
    'Rượu': Color(0xFFE8695F),
    'Thuốc lá': Color(0xFF9E8B7D),
    'Thiết bị điện tử': Color(0xFF5C9BE0),
    'Du lịch': Color(0xFFFF9248),
    'Sức khỏe': Color(0xFFEF5350),
    // Các tên có trong app mẫu (phòng khi TV2/TV5 thêm vào)
    'Nhà ở': Color(0xFFF06A9A),
    'Mượn tiền': Color(0xFFE6B83A),
    'Lương': Color(0xFFE5B73B),
    'Tiền thưởng': Color(0xFF3DBE3D),
    'Khác': Color(0xFFFF7A1F),
  };

  static const Map<String, IconData> _icons = {
    'Mua sắm': Icons.shopping_cart_outlined,
    'Đồ ăn': Icons.restaurant,
    'Điện thoại': Icons.phone_android,
    'Giải trí': Icons.sports_esports_outlined,
    'Giáo dục': Icons.school_outlined,
    'Sắc đẹp': Icons.content_cut,
    'Thể thao': Icons.directions_run,
    'Xã hội': Icons.groups_outlined,
    'Đi lại': Icons.directions_bus_outlined,
    'Quần áo': Icons.checkroom,
    'Ô tô': Icons.directions_car_outlined,
    'Rượu': Icons.wine_bar_outlined,
    'Thuốc lá': Icons.smoking_rooms,
    'Thiết bị điện tử': Icons.computer,
    'Du lịch': Icons.flight,
    'Sức khỏe': Icons.favorite_border,
    'Nhà ở': Icons.home_outlined,
    'Mượn tiền': Icons.account_balance_wallet_outlined,
    'Lương': Icons.work_outline,
    'Tiền thưởng': Icons.emoji_events_outlined,
    'Khác': Icons.paid_outlined,
  };

  static Color colorOf(String category) =>
      _colors[category] ?? Colors.blueGrey.shade300;

  static IconData iconOf(String category) =>
      _icons[category] ?? Icons.monetization_on_outlined;
}
