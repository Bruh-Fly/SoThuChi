import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';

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
    final colors = context.appColors;
    return Container(
      color: colors.keypadSurface,
      child: SafeArea(
        top: false,
        child: Table(
          children: [
            TableRow(
              children: [
                _buildNumKey(context, '7'),
                _buildNumKey(context, '8'),
                _buildNumKey(context, '9'),
                _buildNumKey(context, dateLabel, isAction: true),
              ],
            ),
            TableRow(
              children: [
                _buildNumKey(context, '4'),
                _buildNumKey(context, '5'),
                _buildNumKey(context, '6'),
                _buildNumKey(context, 'C', isAction: true),
              ],
            ),
            TableRow(
              children: [
                _buildNumKey(context, '1'),
                _buildNumKey(context, '2'),
                _buildNumKey(context, '3'),
                _buildNumKey(context, '⌫'),
              ],
            ),
            TableRow(
              children: [
                _buildNumKey(context, '0'),
                _buildNumKey(context, '00'),
                _buildNumKey(context, allowDecimal ? '.' : '000'),
                _buildDoneKey(context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _semanticLabel(String text, bool isDateKey) {
    if (isDateKey) return 'Chọn ngày giao dịch, hiện tại $text';
    switch (text) {
      case 'C':
        return 'Xóa toàn bộ số tiền';
      case '⌫':
        return 'Xóa một chữ số';
      case '.':
        return 'Dấu thập phân';
      default:
        return 'Phím $text';
    }
  }

  Widget _buildNumKey(
    BuildContext context,
    String text, {
    bool isAction = false,
  }) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isDateKey = text == 'Hôm nay' || text.contains('/');
    return TableCell(
      child: Semantics(
        button: true,
        label: _semanticLabel(text, isDateKey),
        excludeSemantics: true,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onKeyPressed(text);
          },
          child: Container(
            height: 50,
            margin: const EdgeInsets.all(2),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: colors.keypadKeyBg,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                style:
                    (isAction
                            ? theme.textTheme.labelLarge
                            : theme.textTheme.titleLarge)
                        ?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: isDateKey
                              ? colors.warning
                              : theme.colorScheme.onSurface,
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoneKey(BuildContext context) {
    final colors = context.appColors;
    return TableCell(
      child: Semantics(
        button: true,
        label: 'Lưu giao dịch',
        child: InkWell(
          onTap: onDone,
          child: Container(
            height: 50,
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: colors.brandYellow,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.check, color: colors.onBrandYellow, size: 28),
          ),
        ),
      ),
    );
  }
}
