import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';
import '../theme/app_colors.dart';
import '../widgets/category/category_icon.dart';
import '../widgets/common/confirm_dialog.dart';
import '../widgets/common/empty_state.dart';

class CategorySettingsScreen extends StatefulWidget {
  final bool isIncome;
  const CategorySettingsScreen({super.key, this.isIncome = false});

  @override
  State<CategorySettingsScreen> createState() => _CategorySettingsScreenState();
}

class _CategorySettingsScreenState extends State<CategorySettingsScreen> {
  late bool income = widget.isIncome;

  Future<void> _delete(CategoryModel category) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Xóa danh mục?',
      content:
          'Xóa “${category.name}” khỏi danh sách? Các giao dịch cũ vẫn được giữ nguyên.',
    );
    if (!confirmed || !mounted) return;
    try {
      await CategoryService.remove(category.id);
      if (mounted) _message('Đã xóa danh mục.');
    } catch (_) {
      if (mounted) _message('Không thể xóa danh mục. Vui lòng thử lại.');
    }
  }

  Future<void> _edit([CategoryModel? category]) async {
    final saved = await Navigator.pushNamed(
      context,
      AppRoutes.addCategory,
      arguments: AddCategoryArgs(
        category: category,
        type: income ? CategoryType.income : CategoryType.expense,
      ),
    );
    if (saved == true && mounted) {
      _message(
        category == null ? 'Đã thêm danh mục.' : 'Đã cập nhật danh mục.',
      );
    }
  }

  void _message(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Cài đặt danh mục'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Chi tiêu')),
                  ButtonSegment(value: true, label: Text('Thu nhập')),
                ],
                selected: {income},
                onSelectionChanged: (value) =>
                    setState(() => income = value.first),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? (isDark ? colors.brandYellow : colors.onBrandYellow)
                        : Colors.transparent,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? (isDark ? colors.onBrandYellow : colors.brandYellow)
                        : (isDark ? scheme.onSurface : colors.onBrandYellow),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: CategoryService.listenable,
        builder: (context, _, _) {
          final items = CategoryService.ofType(income);
          if (items.isEmpty) {
            return const EmptyState(message: 'Chưa có danh mục.');
          }
          return ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorder: (oldIndex, newIndex) =>
                CategoryService.reorder(income, oldIndex, newIndex),
            itemBuilder: (context, index) {
              final category = items[index];
              return Container(
                key: ValueKey(category.id),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    CategoryIcon(
                      iconId: category.iconId,
                      colorHex: category.colorHex,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        category.name,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Xóa ${category.name}',
                      onPressed: () => _delete(category),
                      icon: Icon(
                        Icons.delete_outline,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sửa ${category.name}',
                      onPressed: () => _edit(category),
                      icon: Icon(
                        Icons.edit_outlined,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: index,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.drag_handle,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: FilledButton.icon(
            onPressed: () => _edit(),
            icon: const Icon(Icons.add),
            label: const Text('Thêm danh mục'),
          ),
        ),
      ),
    );
  }
}
