import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../controllers/chart_controller.dart';
import '../services/chart_analytics_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../theme/app_colors.dart';
import '../utils/ui_helpers.dart';
import '../widgets/chart/chart_content.dart';
import '../widgets/chart/chart_range_dialog.dart';
import '../widgets/common/empty_state.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  late final ChartController _controller = ChartController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onPickMode(String v) async {
    if (v == 'range') {
      final r = await showChartRangeDialog(
        context,
        initialRange: _controller.range,
      );
      if (r != null) _controller.setRange(r);
      return;
    }
    const modeMap = {
      'week': ChartMode.week,
      'month': ChartMode.month,
      'year': ChartMode.year,
    };
    _controller.setMode(modeMap[v]!);
  }

  Widget _modeMenu(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;

    PopupMenuItem<String> item(String v, String label, bool on) =>
        PopupMenuItem(
          value: v,
          child: Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
              if (on) Icon(Icons.check, color: colors.income),
            ],
          ),
        );
    return PopupMenuButton<String>(
      tooltip: 'Chọn kỳ thống kê',
      icon: Icon(
        Icons.calendar_month_outlined,
        color: isDark ? scheme.onSurface : colors.onBrandYellow,
        size: 26,
      ),
      onSelected: _onPickMode,
      itemBuilder: (_) => [
        item('week', 'Tuần', _controller.mode == ChartMode.week),
        item('month', 'Tháng', _controller.mode == ChartMode.month),
        item('year', 'Năm', _controller.mode == ChartMode.year),
        item('range', 'Thời gian', _controller.mode == ChartMode.range),
      ],
    );
  }

  Widget _buildPeriodTabs(BuildContext context, List<DateTime> periods) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    Widget tab(String label, bool sel, {String? sub, VoidCallback? onTap}) =>
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: sel ? colors.brandYellow : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                    color: sel ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                ),
                if (sub != null) Text(sub, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        );

    final Widget child;
    if (_controller.mode == ChartMode.range && _controller.range != null) {
      final range = _controller.range!;
      child = Row(
        children: [
          Expanded(
            child: tab(
              '${ChartAnalyticsService.formatDate(range.start)}  →  ${ChartAnalyticsService.formatDate(range.end)}',
              true,
            ),
          ),
        ],
      );
    } else {
      child = ListView.builder(
        scrollDirection: Axis.horizontal,
        reverse: true,
        itemCount: periods.length,
        itemBuilder: (context, i) {
          final p = periods[i];
          final sel = p == _controller.selected;
          return tab(
            ChartAnalyticsService.periodLabel(_controller.mode, p),
            sel,
            sub: sel && _controller.mode == ChartMode.week
                ? ChartAnalyticsService.rangeText(
                    p,
                    ChartAnalyticsService.endOf(ChartMode.week, p),
                  )
                : null,
            onTap: () => _controller.setSelected(p),
          );
        },
      );
    }
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([
          _controller,
          CurrencyService.listenable,
          HiveService.getBox().listenable(),
        ]),
        builder: (context, _) {
          final all = HiveService.getBox().values.toList();
          final periods = ChartAnalyticsService.periods(_controller.mode, all);
          final filtered = ChartAnalyticsService.filter(
            all,
            isIncome: _controller.isIncome,
            mode: _controller.mode,
            selected: _controller.selected,
            range: _controller.range,
          );
          final sorted = ChartAnalyticsService.groupByCategory(filtered);
          final total = sorted.fold(0.0, (s, e) => s + e.value);

          return Column(
            children: [
              T4Header(
                labels: const ['Chi tiêu', 'Thu nhập'],
                index: _controller.isIncome ? 1 : 0,
                onChanged: (i) => _controller.setIncome(i == 1),
                trailing: _modeMenu(context),
              ),
              _buildPeriodTabs(context, periods),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.pie_chart_outline,
                        message:
                            'Không có dữ liệu ${_controller.isIncome ? 'thu nhập' : 'chi tiêu'}\ntrong kỳ này',
                      )
                    : ChartContent(
                        sorted: sorted,
                        total: total,
                        isIncome: _controller.isIncome,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
