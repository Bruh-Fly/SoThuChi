import 'package:flutter/material.dart';

import '../../models/category_model.dart';
import '../../theme/app_colors.dart';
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
    final theme = Theme.of(context);
    final colors = context.appColors;

    if (categories.isEmpty) {
      return const Center(
        child: Text('Chưa có danh mục. Hãy thêm danh mục trong mục Tôi.'),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 8,
        childAspectRatio: 0.78,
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: selected
                        ? Border.all(color: colors.brandYellow, width: 3)
                        : null,
                  ),
                  padding: const EdgeInsets.all(2),
                  child: CategoryIcon(
                    iconId: category.iconId,
                    colorHex: category.colorHex,
                    size: 46,
                    iconSize: 24,
                  ),
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    category.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
