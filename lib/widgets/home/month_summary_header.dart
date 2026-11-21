import 'package:flutter/material.dart';

import '../../services/transaction_summary_service.dart';
import '../common/amount_text.dart';

/// Header tổng quan tháng ở Trang chủ: bộ chọn tháng/năm + Chi tiêu / Thu nhập / Số dư.
class MonthSummaryHeader extends StatelessWidget {
  final int selectedMonth;
  final int selectedYear;
  final MonthlySummary summary;
  final VoidCallback onPickMonth;
  final VoidCallback onPickYear;

  const MonthSummaryHeader({
    super.key,
    required this.selectedMonth,
    required this.selectedYear,
    required this.summary,
    required this.onPickMonth,
    required this.onPickYear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          color: const Color(0xFFFFD740),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onPickMonth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: onPickYear,
                      child: Text(
                        '$selectedYear',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'Thg $selectedMonth',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down, size: 20),
                      ],
                    ),
                  ],
                ),
              ),
              _SummaryColumn(
                title: 'Chi tiêu',
                amount: summary.totalExpense,
                currencyCode: summary.currencyCode,
              ),
              _SummaryColumn(
                title: 'Thu nhập',
                amount: summary.totalIncome,
                currencyCode: summary.currencyCode,
              ),
              _SummaryColumn(
                title: 'Số dư',
                amount: summary.balance,
                currencyCode: summary.currencyCode,
              ),
            ],
          ),
        ),
        if (summary.hasForeignCurrency)
          Container(
            width: double.infinity,
            color: const Color(0xFFFFF8E1),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              'Tổng đang quy đổi tham khảo sang ${summary.currencyCode} theo tỷ giá trong Cài đặt.',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
      ],
    );
  }
}

class _SummaryColumn extends StatelessWidget {
  final String title;
  final double amount;
  final String currencyCode;

  const _SummaryColumn({
    required this.title,
    required this.amount,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 6),
        AmountText(
          amount: amount,
          currencyCode: currencyCode,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
