import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../services/chart_analytics_service.dart';
import '../../utils/category_style.dart';
import '../../utils/ui_helpers.dart';
import '../common/amount_text.dart';

/// Nội dung biểu đồ donut + chú thích + danh sách tỷ trọng từng danh mục.
class ChartContent extends StatelessWidget {
  final List<MapEntry<String, double>> sorted;
  final double total;

  const ChartContent({super.key, required this.sorted, required this.total});

  @override
  Widget build(BuildContext context) {
    final legend = ChartAnalyticsService.legendEntries(sorted);
    final maxValue = sorted.first.value;

    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            child: Row(
              children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 52,
                          startDegreeOffset: -90,
                          sections: [
                            for (var i = 0; i < legend.length; i++)
                              PieChartSectionData(
                                color: CategoryStyle.donutColor(i),
                                value: legend[i].value,
                                radius: 26,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: FittedBox(
                          child: AmountText(
                            amount: total,
                            compact: true,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: T4.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < legend.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: T4.bg,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: CategoryStyle.donutColor(i),
                                    width: 4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  legend[i].key,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: T4.text,
                                  ),
                                ),
                              ),
                              Text(
                                fmtPercent(legend[i].value / total * 100),
                                style: TextStyle(fontSize: 16, color: T4.text),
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
          Divider(height: 1, color: T4.line),
          for (final e in sorted)
            _CategoryBarRow(entry: e, total: total, maxValue: maxValue),
          const SizedBox(height: 90),
        ],
      ),
    );
  }
}

class _CategoryBarRow extends StatelessWidget {
  final MapEntry<String, double> entry;
  final double total;
  final double maxValue;

  const _CategoryBarRow({
    required this.entry,
    required this.total,
    required this.maxValue,
  });

  @override
  Widget build(BuildContext context) {
    final color = CategoryStyle.colorOf(entry.key);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: T4.line)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: color,
            child: Icon(
              CategoryStyle.iconOf(entry.key),
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: TextStyle(fontSize: 19, color: T4.text),
                      ),
                    ),
                    AmountText(
                      amount: entry.value,
                      style: TextStyle(fontSize: 18, color: T4.text),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, cons) {
                    final avail = math.max(0.0, cons.maxWidth - 68);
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
                          style: TextStyle(fontSize: 14, color: T4.sub),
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
