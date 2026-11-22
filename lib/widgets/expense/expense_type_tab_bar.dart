import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../utils/motion_utils.dart';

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
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;
    final barBg = isDark ? theme.colorScheme.surface : colors.brandYellow;
    final borderColor = isDark
        ? theme.colorScheme.outline
        : colors.onBrandYellow;

    return Container(
      color: barBg,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            _buildTab(context, 'Chi tiêu', activeIndex == 0, 0),
            _buildTab(context, 'Thu nhập', activeIndex == 1, 1),
            _buildTab(context, 'Chuyển khoản', activeIndex == 2, 2),
            IconButton(
              tooltip: 'Cài đặt danh mục',
              onPressed: onOpenCategorySettings,
              icon: Icon(
                Icons.settings_outlined,
                color: isDark
                    ? theme.colorScheme.onSurface
                    : colors.onBrandYellow,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(
    BuildContext context,
    String title,
    bool isActive,
    int index,
  ) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;
    final activeBg = isDark ? colors.brandYellow : colors.onBrandYellow;
    final activeFg = isDark ? colors.onBrandYellow : colors.brandYellow;
    final inactiveFg = isDark
        ? theme.colorScheme.onSurface
        : colors.onBrandYellow;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () {
          HapticFeedback.selectionClick();
          onTabSelected(index);
        },
        child: AnimatedContainer(
          duration: MotionUtils.of(context, MotionUtils.medium),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedDefaultTextStyle(
              duration: MotionUtils.of(context, MotionUtils.medium),
              style:
                  (theme.textTheme.labelLarge ?? const TextStyle()).copyWith(
                    color: isActive ? activeFg : inactiveFg,
                  ),
              child: Text(title, maxLines: 1),
            ),
          ),
        ),
      ),
    );
  }
}
