import 'package:flutter/material.dart';
import '../../data/categories/category_colors.dart';

class CategoryColorPicker extends StatelessWidget {
  final String selectedColor;
  final ValueChanged<String> onColorSelected;

  const CategoryColorPicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 5,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1,
    ),
    itemCount: CategoryColors.allColors.length,
    itemBuilder: (context, index) {
      final color = CategoryColors.allColors[index];
      final selected = color.hex == selectedColor;
      return Semantics(
        button: true,
        selected: selected,
        label: color.name,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => onColorSelected(color.hex),
          child: CircleAvatar(
            backgroundColor: color.color,
            child: selected
                ? const Icon(Icons.check, color: Colors.white)
                : null,
          ),
        ),
      );
    },
  );
}
