import 'package:flutter/material.dart';
import '../../data/categories/category_colors.dart';
import '../../data/categories/category_icons.dart';

class CategoryIcon extends StatelessWidget {
  final String iconId;
  final String colorHex;
  final double size;
  final double iconSize;

  const CategoryIcon({
    super.key,
    required this.iconId,
    required this.colorHex,
    this.size = 44,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: CategoryColors.getColor(colorHex),
    child: Icon(
      CategoryIcons.getIcon(iconId),
      size: iconSize,
      color: Colors.white,
    ),
  );
}
