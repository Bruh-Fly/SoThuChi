import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';
import '../widgets/category/category_icon.dart';
import 'add_category_screen.dart';

class CategorySettingsScreen extends StatefulWidget {
  final bool isIncome;
  const CategorySettingsScreen({super.key, this.isIncome = false});

  @override
  State<CategorySettingsScreen> createState() => _CategorySettingsScreenState();
}

class _CategorySettingsScreenState extends State<CategorySettingsScreen> {
  late bool income = widget.isIncome;

  Future<void> _delete(CategoryModel category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa danh mục?'),
        content: Text(
          'Xóa “${category.name}” khỏi danh sách? Các giao dịch cũ vẫn được giữ nguyên.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await CategoryService.remove(category.id);
      if (mounted) _message('Đã xóa danh mục.');
    } catch (_) {
      if (mounted) _message('Không thể xóa danh mục. Vui lòng thử lại.');
    }
  }

  Future<void> _edit([CategoryModel? category]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddCategoryScreen(
          category: category,
          type: income ? CategoryType.income : CategoryType.expense,
        ),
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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: const Color(0xffffdf40),
      foregroundColor: Colors.black,
      centerTitle: true,
      title: const Text(
        'Cài đặt danh mục',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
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
                      ? Colors.black
                      : const Color(0xffffdf40),
                ),
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? const Color(0xffffdf40)
                      : Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    body: ValueListenableBuilder(
      valueListenable: CategoryService.listenable,
          builder: (context, _, child) {
        final items = CategoryService.ofType(income);
        if (items.isEmpty) {
          return const Center(child: Text('Chưa có danh mục.'));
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
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xfff3f3f3))),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Xóa ${category.name}',
                    onPressed: () => _delete(category),
                    icon: const Icon(Icons.delete_outline, color: Colors.grey),
                  ),
                  IconButton(
                    tooltip: 'Sửa ${category.name}',
                    onPressed: () => _edit(category),
                    icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: const SizedBox(
                      width: 40,
                      height: 48,
                      child: Icon(
                        Icons.drag_handle,
                        color: Colors.grey,
                        size: 28,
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
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        child: FilledButton.icon(
          onPressed: () => _edit(),
          icon: const Icon(Icons.add, size: 26),
          label: const Text('Thêm danh mục', style: TextStyle(fontSize: 18)),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xffffdf40),
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    ),
  );
}
