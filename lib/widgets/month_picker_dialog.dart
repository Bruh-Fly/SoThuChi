import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

Future<DateTime?> showMonthPickerDialog(
  BuildContext context, {
  required int month,
  required int year,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _MonthPickerDialog(month: month, year: year),
  );
}

class _MonthPickerDialog extends StatefulWidget {
  final int month;
  final int year;
  const _MonthPickerDialog({required this.month, required this.year});

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  late int m = widget.month;
  late int y = widget.year;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final nowYear = DateTime.now().year;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tháng $m năm $y', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                PopupMenuButton<int>(
                  onSelected: (v) => setState(() => y = v),
                  itemBuilder: (_) => [
                    for (var i = nowYear - 10; i <= nowYear + 5; i++)
                      PopupMenuItem(value: i, child: Text('$i')),
                  ],
                  child: Row(
                    children: [
                      Text(
                        '$y',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Năm trước',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(() => y--),
                ),
                IconButton(
                  tooltip: 'Năm sau',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => setState(() => y++),
                ),
              ],
            ),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              childAspectRatio: 1.5,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 1; i <= 12; i++)
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => m = i),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: i == m
                              ? colors.brandYellow
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Thg $i',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: i == m
                                  ? colors.onBrandYellow
                                  : scheme.onSurface,
                              fontWeight: i == m
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Hủy'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, DateTime(y, m)),
                    child: Text('Xác nhận', style: theme.textTheme.labelLarge),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
