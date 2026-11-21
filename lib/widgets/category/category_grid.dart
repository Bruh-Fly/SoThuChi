import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import 'category_icon.dart';

class CategoryGrid extends StatelessWidget {
  final List<CategoryModel> categories;
  final String? selectedCategoryId;
  final ValueChanged<CategoryModel> onCategorySelected;

  const CategoryGrid({
    super.key,
    required this.categories,
    required this.onCategorySelected,
    this.selectedCategoryId,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Center(
        child: Text('Chưa có danh mục. Hãy thêm danh mục trong mục Tôi.'),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: .9,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final selected = category.id == selectedCategoryId;
        return Semantics(
          button: true,
          selected: selected,
          label: category.name,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onCategorySelected(category),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: selected
                        ? Border.all(color: const Color(0xffffd740), width: 3)
                        : null,
                  ),
                  padding: const EdgeInsets.all(2),
                  child: CategoryIcon(
                    iconId: category.iconId,
                    colorHex: category.colorHex,
                    size: 52,
                    iconSize: 27,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
