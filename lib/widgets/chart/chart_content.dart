import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../services/chart_analytics_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/category_style.dart';
import '../../utils/ui_helpers.dart';
import '../common/amount_text.dart';

/// Nội dung biểu đồ donut + chú thích + danh sách tỷ trọng từng danh mục.
/// Màu biểu đồ và nhãn tương thích đầy đủ cả Light và Dark mode.
class ChartContent extends StatelessWidget {
  final List<MapEntry<String, double>> sorted;
  final double total;
  final bool isIncome;

  const ChartContent({
    super.key,
    required this.sorted,
    required this.total,
    this.isIncome = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final legend = ChartAnalyticsService.legendEntries(sorted);
    final maxValue = sorted.first.value;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: scheme.surface,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            child: Row(
              children: [
                SizedBox(
                  width: 156,
                  height: 156,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 50,
                          startDegreeOffset: -90,
                          sections: [
                            for (var i = 0; i < legend.length; i++)
                              PieChartSectionData(
                                color: CategoryStyle.donutColor(i),
                                value: legend[i].value,
                                radius: 24,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 34),
                        child: FittedBox(
                          child: AmountText(
                            amount: total,
                            compact: true,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < legend.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: scheme.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: CategoryStyle.donutColor(i),
                                    width: 4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  legend[i].key,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                              Text(
                                fmtPercent(legend[i].value / total * 100),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final e in sorted)
            _CategoryBarRow(
              entry: e,
              total: total,
              maxValue: maxValue,
              isIncome: isIncome,
            ),
          const SizedBox(height: 88),
        ],
      ),
    );
  }
}

class _CategoryBarRow extends StatelessWidget {
  final MapEntry<String, double> entry;
  final double total;
  final double maxValue;
  final bool isIncome;

  const _CategoryBarRow({
    required this.entry,
    required this.total,
    required this.maxValue,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final color = CategoryStyle.colorOf(entry.key);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color,
            child: Icon(
              CategoryStyle.iconOf(entry.key),
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    AmountText(
                      amount: entry.value,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: isIncome ? colors.income : colors.expense,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, cons) {
                    final avail = math.max(0.0, cons.maxWidth - 72);
                    final barW = math.max(
                      10.0,
                      avail * entry.value / maxValue,
                    );
                    return Row(
                      children: [
                        Container(
                          width: barW,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          fmtPercent(entry.value / total * 100),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
