import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/budget_service.dart';
import '../utils/ui_helpers.dart';

// Vòng tròn % ngân sách đã dùng
class BudgetRing extends StatelessWidget {
  //Nhận dữ liệu tổng hợp về hạn mức, chi tiêu và trạng thái ngân sách
  final BudgetSummary summary;
  const BudgetRing({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {

      // Lấy màu hiển thị dựa trên trạng thái ngân sách, chẳng hạn bình thường hoặc vượt hạn mức
    final color = T4.statusColor(summary.status);
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: summary.hasBudget ? math.min(1.0, summary.ratio) : 0.0,
              strokeWidth: 5,
              color: color,
              backgroundColor: T4.line,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(summary.hasBudget ? fmtPercent(summary.ratio * 100) : '--',
                  style: TextStyle(fontSize: 15, color: color)),
              const SizedBox(height: 2),
              Text(T4.statusLabel(summary.status),
                  style: TextStyle(fontSize: 12, color: T4.sub)),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget nội bộ tạo đường kẻ ngang bằng nhiều đoạn ngắn
class _Dashed extends StatelessWidget {
  const _Dashed();
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, cons) {
      final n = (cons.maxWidth / 6).floor();
      return Row(
        children: List.generate(
          n,
          (_) => Expanded(
              child: Container(height: 1, margin: const EdgeInsets.only(right: 3), color: T4.line)),
        ),
      );
    });
  }
}

// Thẻ ngân sách tiêu đề (+icon) · Ngân sách / Chi tiêu / Còn lại · vòng tròn %.
class BudgetInfoCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Color? iconColor;
  final BudgetSummary summary;
  final Widget trailing; // chevron (Báo cáo) hoặc bút chì (Ngân sách)
  final VoidCallback? onTap;

  const BudgetInfoCard({
    super.key,
    required this.title,
    required this.summary,
    required this.trailing,
    this.icon,
    this.iconColor,
    this.onTap,
  });

  Widget _row( String label, String value, {Color? valueColor}) => Row(
        children: [
          Text(label, style: TextStyle(fontSize: 16, color: T4.sub)),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 16, color: valueColor ?? T4.text)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final negative = summary.remaining < 0;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: T4.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: iconColor ?? T4.yellow,
                      child: Icon(icon, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(title,
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600, color: T4.text.withValues(alpha: 0.85))),
                  ),
                  trailing,
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _row( 'Ngân sách :', fmtMoney(summary.limit)),
                        const SizedBox(height: 10),
                        _row( 'Chi tiêu :', fmtMoney(summary.spent)),
                        const SizedBox(height: 12),
                        const _Dashed(),
                        const SizedBox(height: 12),
                        _row( 'Còn lại :', fmtMoney(summary.remaining),
                            valueColor: negative ? T4.red : T4.text),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  BudgetRing(summary: summary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
