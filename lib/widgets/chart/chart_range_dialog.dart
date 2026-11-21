import 'package:flutter/material.dart';

import '../../services/chart_analytics_service.dart';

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
        final theme = Theme.of(ctx);
        final scheme = theme.colorScheme;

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
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(label, style: theme.textTheme.titleSmall),
                ),
                Text(
                  ChartAnalyticsService.formatDate(v),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        );

        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row('Thời gian bắt đầu', start, true),
                const Divider(height: 1),
                row('Thời gian kết thúc', end, false),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Hủy'),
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
                          style: theme.textTheme.labelLarge,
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
