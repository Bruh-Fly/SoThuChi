import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/budget.dart';
import '../theme/app_colors.dart';

final NumberFormat _moneyFmt = NumberFormat('#,###', 'vi_VN');
final NumberFormat _decimalFmt = NumberFormat('0.00', 'vi_VN');

String fmtMoney(double v) => _moneyFmt.format(v.round());

String fmtPercent(double p) => '${_decimalFmt.format(p)}%';

String fmtCompact(double v) {
  if (v.abs() >= 1000000) return '${_decimalFmt.format(v / 1000000)} triệu';
  return fmtMoney(v);
}

class T4 {
  T4._();

  static Color statusColorOf(BuildContext context, BudgetStatus s) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    return switch (s) {
      BudgetStatus.none => scheme.outline,
      BudgetStatus.normal => colors.income,
      BudgetStatus.warning => colors.warning,
      BudgetStatus.exceeded => colors.expense,
    };
  }

  static String statusLabel(BudgetStatus s) => switch (s) {
    BudgetStatus.none => '',
    BudgetStatus.normal => 'Đã dùng',
    BudgetStatus.warning => 'Sắp vượt',
    BudgetStatus.exceeded => 'Vượt quá',
  };
}

class T4Segmented extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  const T4Segmented({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isDark = theme.brightness == Brightness.dark;
    final activeBg = isDark ? colors.brandYellow : colors.onBrandYellow;
    final activeFg = isDark ? colors.onBrandYellow : colors.brandYellow;
    final inactiveFg = isDark
        ? theme.colorScheme.onSurface
        : colors.onBrandYellow;
    final borderColor = isDark
        ? theme.colorScheme.outline
        : colors.onBrandYellow;

    bool on(Set<WidgetState> s) => s.contains(WidgetState.selected);

    return SegmentedButton<int>(
      showSelectedIcon: false,
      expandedInsets: EdgeInsets.zero,
      segments: [
        for (var i = 0; i < labels.length; i++)
          ButtonSegment<int>(
            value: i,
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(labels[i], maxLines: 1),
            ),
          ),
      ],
      selected: {index},
      onSelectionChanged: (s) => onChanged(s.first),
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => on(s) ? activeBg : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => on(s) ? activeFg : inactiveFg,
        ),
        textStyle: WidgetStateProperty.resolveWith(
          (s) => theme.textTheme.labelLarge?.copyWith(
            fontWeight: on(s) ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        side: WidgetStatePropertyAll(BorderSide(color: borderColor, width: 1)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}

class T4Header extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final Widget? trailing;

  const T4Header({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? theme.colorScheme.surface : context.appColors.brandYellow;

    return Container(
      color: bg,
      padding: EdgeInsets.fromLTRB(
        12,
        MediaQuery.of(context).padding.top + 8,
        12,
        10,
      ),
      child: Row(
        children: [
          const Spacer(flex: 2),
          Expanded(
            flex: 6,
            child: T4Segmented(
              labels: labels,
              index: index,
              onChanged: onChanged,
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing ?? const SizedBox(),
            ),
          ),
        ],
      ),
    );
  }
}
