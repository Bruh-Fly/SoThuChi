import 'package:flutter/material.dart';

import '../../data/categories/category_groups.dart';
import '../../data/categories/category_icons.dart';

class CategoryIconPicker extends StatelessWidget {
  final String selectedIconId;
  final Color selectedColor;
  final ValueChanged<String> onIconSelected;

  const CategoryIconPicker({
    super.key,
    required this.selectedIconId,
    required this.selectedColor,
    required this.onIconSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        for (final group in CategoryGroups.iconIdsByGroup.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Text(group.key, style: theme.textTheme.titleMedium),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: group.value.length,
            itemBuilder: (context, index) {
              final iconId = group.value[index];
              final selected = iconId == selectedIconId;
              return Semantics(
                button: true,
                selected: selected,
                label: '${group.key}, biểu tượng ${index + 1}',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => onIconSelected(iconId),
                  child: CircleAvatar(
                    backgroundColor: selected
                        ? selectedColor
                        : scheme.surfaceContainer,
                    child: Icon(
                      CategoryIcons.getIcon(iconId),
                      size: 24,
                      color: selected ? Colors.white : scheme.onSurface,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
