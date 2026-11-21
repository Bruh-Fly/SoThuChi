import 'package:flutter/material.dart';

/// Bàn phím số nhập giao dịch (hỗ trợ phím dấu thập phân `.` hoặc `000` theo loại tiền).
class ExpenseKeypad extends StatelessWidget {
  final String dateLabel;
  final bool allowDecimal;
  final ValueChanged<String> onKeyPressed;
  final VoidCallback onDone;

  const ExpenseKeypad({
    super.key,
    required this.dateLabel,
    required this.allowDecimal,
    required this.onKeyPressed,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[300],
      child: Table(
        children: [
          TableRow(
            children: [
              _buildNumKey('7'),
              _buildNumKey('8'),
              _buildNumKey('9'),
              _buildNumKey(dateLabel, isAction: true),
            ],
          ),
          TableRow(
            children: [
              _buildNumKey('4'),
              _buildNumKey('5'),
              _buildNumKey('6'),
              _buildNumKey('C', isAction: true),
            ],
          ),
          TableRow(
            children: [
              _buildNumKey('1'),
              _buildNumKey('2'),
              _buildNumKey('3'),
              _buildNumKey('⌫'),
            ],
          ),
          TableRow(
            children: [
              _buildNumKey('0'),
              _buildNumKey('00'),
              _buildNumKey(allowDecimal ? '.' : '000'),
              _buildDoneKey(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumKey(String text, {bool isAction = false}) {
    final isDateKey = text == 'Hôm nay' || text.contains('/');
    return TableCell(
      child: InkWell(
        onTap: () => onKeyPressed(text),
        child: Container(
          height: 50,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: isAction ? 14 : 20,
              fontWeight: FontWeight.w500,
              color: isDateKey ? Colors.orange[700] : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoneKey() {
    return TableCell(
      child: InkWell(
        onTap: onDone,
        child: Container(
          height: 50,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: const Color(0xFFFFD740),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.check, color: Colors.black, size: 28),
        ),
      ),
    );
  }
}
