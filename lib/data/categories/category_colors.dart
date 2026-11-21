import 'package:flutter/material.dart';

class CategoryColor {
  final String hex;
  final String name;
  const CategoryColor(this.hex, this.name);
  Color get color => CategoryColors.getColor(hex);
}

class CategoryColors {
  static const List<CategoryColor> allColors = [
    CategoryColor('#FFFF686B', 'Đỏ'),
    CategoryColor('#FFEC796B', 'Đỏ cam'),
    CategoryColor('#FFCE9888', 'Nâu'),
    CategoryColor('#FFFF8124', 'Cam'),
    CategoryColor('#FFFFBA83', 'Cam nhạt'),
    CategoryColor('#FFE1AD34', 'Vàng'),
    CategoryColor('#FFCBB51D', 'Vàng đậm'),
    CategoryColor('#FF8BB522', 'Xanh lá'),
    CategoryColor('#FF36CB19', 'Xanh lá sáng'),
    CategoryColor('#FF25C99A', 'Xanh ngọc'),
    CategoryColor('#FF60C1CA', 'Xanh cyan'),
    CategoryColor('#FF4BAAD0', 'Xanh dương'),
    CategoryColor('#FF5889FA', 'Xanh dương đậm'),
    CategoryColor('#FF9D8DFA', 'Tím'),
    CategoryColor('#FFBD7ED4', 'Tím hồng'),
  ];

  static Color getColor(String value) {
    final normalized = value.replaceFirst('#', '');
    final argb = normalized.length == 6 ? 'FF$normalized' : normalized;
    return Color(int.tryParse(argb, radix: 16) ?? 0xffff686b);
  }

  static String toHex(int argb) =>
      '#${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';
}
