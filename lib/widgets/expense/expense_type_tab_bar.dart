import 'package:flutter/material.dart';

/// Thanh chọn loại giao dịch (Chi tiêu / Thu nhập / Chuyển khoản) kèm nút cài đặt danh mục.
class ExpenseTypeTabBar extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onOpenCategorySettings;

  const ExpenseTypeTabBar({
    super.key,
    required this.activeIndex,
    required this.onTabSelected,
    required this.onOpenCategorySettings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFD740),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black87),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            _buildTab('Chi tiêu', activeIndex == 0, 0),
            _buildTab('Thu nhập', activeIndex == 1, 1),
            _buildTab('Chuyển khoản', activeIndex == 2, 2),
            IconButton(
              tooltip: 'Cài đặt danh mục',
              onPressed: onOpenCategorySettings,
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String title, bool isActive, int index) => Expanded(
    child: GestureDetector(
      onTap: () => onTabSelected(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? const Color(0xFFFFD740) : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  );
}
