import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/budget.dart';
import 'category_style.dart';

//  Định dạng số kiểu Việt Nam
final NumberFormat _moneyFmt = NumberFormat('#,###', 'vi_VN');
final NumberFormat _decimalFmt = NumberFormat('0.00', 'vi_VN');

// 3513701 -> "3.513.701" ; số âm -> "-1.621.701"
String fmtMoney(double v) => _moneyFmt.format(v.round());

// 51.18 -> "51,18%"
String fmtPercent(double p) => '${_decimalFmt.format(p)}%';

// 2179000 -> "2,18 triệu" ; nhỏ hơn 1 triệu -> "585.000"
String fmtCompact(double v) {
  if (v >= 1000000) return '${_decimalFmt.format(v / 1000000)} triệu';
  return fmtMoney(v);
}

// Màu theo theme
class T4 {
  T4._();

  static const Color yellow = CategoryStyle.primaryYellow;
  static const Color red = Color(0xFFE53935);
  static const Color bg = Color(0xFFF5F5F5);
  static const Color card = Colors.white;
  static const Color key = Color(0xFFEEEEEE);
  static const Color text = Colors.black87;
  static const Color sub = Colors.black54;
  static const Color line = Colors.black12;

  static Color statusColor(BudgetStatus s) {
    switch (s) {
      case BudgetStatus.none:     return Colors.grey;
      case BudgetStatus.normal:   return yellow;
      case BudgetStatus.warning:  return Colors.orange;
      case BudgetStatus.exceeded: return red;
    }
  }

  static String statusLabel(BudgetStatus s) {
    switch (s) {
      case BudgetStatus.none:     return '';
      case BudgetStatus.normal:   return 'Đã dùng';
      case BudgetStatus.warning:  return 'Sắp vượt';
      case BudgetStatus.exceeded: return 'Vượt quá';
    }
  }
}

//  Nút gạt 2 lựa chọn 
// Dùng SegmentedButton có sẵn của Material 3
class T4Segmented extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const T4Segmented({super.key, required this.labels, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    bool on(Set<WidgetState> s) => s.contains(WidgetState.selected);
    return SegmentedButton<int>(
      showSelectedIcon: false,
      expandedInsets: EdgeInsets.zero, // giãn đều hết chiều ngang
      segments: [
        for (var i = 0; i < labels.length; i++)
          ButtonSegment<int>(value: i, label: Text(labels[i])),
      ],
      selected: {index},
      onSelectionChanged: (s) => onChanged(s.first),
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((s) => on(s) ? Colors.black : Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith((s) => on(s) ? T4.yellow : T4.text),
        textStyle: WidgetStateProperty.resolveWith((s) =>
            TextStyle(fontSize: 15, fontWeight: on(s) ? FontWeight.bold : FontWeight.normal)),
        side: WidgetStatePropertyAll(BorderSide(color: T4.text, width: 0.8)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
      ),
    );
  }
}

// Thanh đầu trang nút gạt ở giữa + widget phụ bên phải (icon lịch)
class T4Header extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final Widget? trailing;
  const T4Header({super.key, required this.labels, required this.index, required this.onChanged, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
     color: T4.yellow,
      padding: EdgeInsets.fromLTRB(12, MediaQuery.of(context).padding.top + 8, 12, 10),
      child: Row(
        children: [
          const Spacer(flex: 2),
          Expanded(flex: 6, child: T4Segmented(labels: labels, index: index, onChanged: onChanged)),
          Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: trailing ?? const SizedBox())),
        ],
      ),
    );
  }
}
