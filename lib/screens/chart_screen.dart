import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../controllers/chart_controller.dart';
import '../services/chart_analytics_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../utils/category_style.dart';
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
  static const Color _yellow = CategoryStyle.primaryYellow;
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

  Widget _modeMenu() {
    PopupMenuItem<String> item(String v, String label, bool on) =>
        PopupMenuItem(
          value: v,
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 17)),
              ),
              if (on) const Icon(Icons.check, color: _yellow),
            ],
          ),
        );
    return PopupMenuButton<String>(
      icon: Icon(Icons.calendar_month_outlined, color: T4.text, size: 28),
      onSelected: _onPickMode,
      itemBuilder: (_) => [
        item('week', 'Tuần', _controller.mode == ChartMode.week),
        item('month', 'Tháng', _controller.mode == ChartMode.month),
        item('year', 'Năm', _controller.mode == ChartMode.year),
        item('range', 'Thời gian', _controller.mode == ChartMode.range),
      ],
    );
  }

  Widget _buildPeriodTabs(List<DateTime> periods) {
    Widget tab(String label, bool sel, {String? sub, VoidCallback? onTap}) =>
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: sel ? _yellow : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                    color: sel ? T4.text : T4.sub,
                  ),
                ),
                if (sub != null)
                  Text(sub, style: TextStyle(fontSize: 12, color: T4.sub)),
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
      height: 60,
      decoration: BoxDecoration(
        color: T4.bg,
        border: Border(bottom: BorderSide(color: T4.line)),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T4.bg,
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
                trailing: _modeMenu(),
              ),
              _buildPeriodTabs(periods),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.pie_chart_outline,
                        message:
                            'Không có dữ liệu ${_controller.isIncome ? 'thu nhập' : 'chi tiêu'}\ntrong kỳ này',
                      )
                    : ChartContent(sorted: sorted, total: total),
              ),
            ],
          );
        },
      ),
    );
  }
}
