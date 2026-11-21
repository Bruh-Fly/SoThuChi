import 'package:flutter/material.dart';

import '../../services/transaction_summary_service.dart';
import '../../theme/app_colors.dart';
import '../common/amount_text.dart';

/// Header tổng quan tháng ở Trang chủ: bộ chọn tháng/năm + Chi tiêu / Thu nhập / Số dư.
/// Dùng Expanded + FittedBox để chống tràn chữ ở màn 320dp và textScaler 2.0 (sửa D-05).
class MonthSummaryHeader extends StatelessWidget {
  final int selectedMonth;
  final int selectedYear;
  final MonthlySummary summary;
  final VoidCallback onPickMonth;
  final VoidCallback onPickYear;

  const MonthSummaryHeader({
    super.key,
    required this.selectedMonth,
    required this.selectedYear,
    required this.summary,
    required this.onPickMonth,
    required this.onPickYear,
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          color: headerBg,
          child: Row(
            children: [
              InkWell(
                onTap: onPickMonth,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: onPickYear,
                        child: Text(
                          '$selectedYear',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: headerSub,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Thg $selectedMonth',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: headerFg,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(Icons.arrow_drop_down, size: 20, color: headerFg),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryColumn(
                  title: 'Chi tiêu',
                  amount: summary.totalExpense,
                  currencyCode: summary.currencyCode,
                  labelColor: headerSub,
                  valueColor: headerFg,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _SummaryColumn(
                  title: 'Thu nhập',
                  amount: summary.totalIncome,
                  currencyCode: summary.currencyCode,
                  labelColor: headerSub,
                  valueColor: headerFg,
                ),
              ),
              const SizedBox(width: 6),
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
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            title,
            maxLines: 1,
            style: textTheme.bodySmall?.copyWith(color: labelColor),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: AmountText(
            amount: amount,
            currencyCode: currencyCode,
            maxLines: 1,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
