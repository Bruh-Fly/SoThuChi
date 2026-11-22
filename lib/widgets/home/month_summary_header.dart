import 'package:flutter/material.dart';

import '../../services/transaction_summary_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/motion_utils.dart';
import '../common/amount_text.dart';

/// Header tổng quan tháng ở Trang chủ: thanh chọn tháng thống nhất (◀ Thg M/YYYY ▶)
/// và 3 cột Chi tiêu / Thu nhập / Số dư.
/// Dùng Expanded + FittedBox để chống tràn chữ ở màn 320dp và textScaler 2.0 (D-05, E-04).
class MonthSummaryHeader extends StatelessWidget {
  final int selectedMonth;
  final int selectedYear;
  final MonthlySummary summary;
  final VoidCallback onPickMonthYear;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const MonthSummaryHeader({
    super.key,
    required this.selectedMonth,
    required this.selectedYear,
    required this.summary,
    required this.onPickMonthYear,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;
    final headerBg = isDark ? theme.colorScheme.surface : colors.brandYellow;
    final headerFg = isDark
        ? theme.colorScheme.onSurface
        : colors.onBrandYellow;
    final headerSub = isDark
        ? theme.colorScheme.onSurfaceVariant
        : colors.onBrandYellow.withValues(alpha: 0.75);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 14),
          color: headerBg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Tháng trước',
                    onPressed: onPreviousMonth,
                    icon: Icon(Icons.chevron_left, color: headerFg),
                  ),
                  Flexible(
                    child: InkWell(
                      onTap: onPickMonthYear,
                      borderRadius: BorderRadius.circular(20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Tháng $selectedMonth / $selectedYear',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: headerFg,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_drop_down,
                                  size: 20,
                                  color: headerFg,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tháng sau',
                    onPressed: onNextMonth,
                    icon: Icon(Icons.chevron_right, color: headerFg),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _SummaryColumn(
                        title: 'Chi tiêu',
                        amount: summary.totalExpense,
                        currencyCode: summary.currencyCode,
                        labelColor: headerSub,
                        valueColor: headerFg,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryColumn(
                        title: 'Thu nhập',
                        amount: summary.totalIncome,
                        currencyCode: summary.currencyCode,
                        labelColor: headerSub,
                        valueColor: headerFg,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryColumn(
                        title: 'Số dư',
                        amount: summary.balance,
                        currencyCode: summary.currencyCode,
                        labelColor: headerSub,
                        valueColor: headerFg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (summary.hasForeignCurrency)
          Container(
            width: double.infinity,
            color: colors.noticeBannerBg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              'Tổng đang quy đổi tham khảo sang ${summary.currencyCode} theo tỷ giá trong Cài đặt.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.noticeBannerFg,
              ),
            ),
          ),
      ],
    );
  }
}

class _SummaryColumn extends StatelessWidget {
  final String title;
  final double amount;
  final String currencyCode;
  final Color labelColor;
  final Color valueColor;

  const _SummaryColumn({
    required this.title,
    required this.amount,
    required this.currencyCode,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            maxLines: 1,
            style: textTheme.bodySmall?.copyWith(color: labelColor),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: amount),
            duration: MotionUtils.of(context, MotionUtils.medium),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) => AmountText(
              amount: animatedValue,
              currencyCode: currencyCode,
              maxLines: 1,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
