import 'package:flutter/material.dart';

import '../../services/chart_analytics_service.dart';
import '../../utils/ui_helpers.dart';

/// Hộp thoại chọn khoảng thời gian bắt đầu / kết thúc cho màn Biểu đồ.
Future<DateTimeRange?> showChartRangeDialog(
  BuildContext context, {
  DateTimeRange? initialRange,
}) {
  final now = DateTime.now();
  var start = initialRange?.start ?? DateTime(now.year, now.month, 1);
  var end = initialRange?.end ?? DateTime(now.year, now.month + 1, 0);

  return showDialog<DateTimeRange>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) {
        Future<void> pick(bool isStart) async {
          final d = await showDatePicker(
            context: ctx,
            initialDate: isStart ? start : end,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (d == null) return;
          setD(() {
            if (isStart) {
              start = d;
              if (end.isBefore(start)) end = start;
            } else {
              end = d;
              if (end.isBefore(start)) start = end;
            }
          });
        }

        Widget row(String label, DateTime v, bool isStart) => InkWell(
          onTap: () => pick(isStart),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: T4.text,
                    ),
                  ),
                ),
                Text(
                  ChartAnalyticsService.formatDate(v),
                  style: TextStyle(fontSize: 16, color: T4.sub),
                ),
                Icon(Icons.chevron_right, color: T4.sub),
              ],
            ),
          ),
        );

        return Dialog(
          backgroundColor: T4.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row('Thời gian bắt đầu', start, true),
                Divider(height: 1, color: T4.line),
                row('Thời gian kết thúc', end, false),
                Divider(height: 1, color: T4.line),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Hủy',
                          style: TextStyle(fontSize: 17, color: T4.text),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(
                          ctx,
                          DateTimeRange(start: start, end: end),
                        ),
                        child: Text(
                          'Xác nhận',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: T4.text,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
