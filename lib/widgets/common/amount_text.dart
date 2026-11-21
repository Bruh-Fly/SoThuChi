import 'package:flutter/material.dart';

import '../../services/currency_service.dart';

/// Hiển thị số tiền nhất quán theo tiền tệ, hỗ trợ dấu +/-, rút gọn và tabular figures.
class AmountText extends StatelessWidget {
  final double amount;
  final String? currencyCode;
  final String prefix;
  final bool compact;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const AmountText({
    super.key,
    required this.amount,
    this.currencyCode,
    this.prefix = '',
    this.compact = false,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final formatted = compact
        ? CurrencyService.formatCompact(amount, currencyCode: currencyCode)
        : CurrencyService.format(amount, currencyCode: currencyCode);
    final baseStyle = style ?? const TextStyle();
    return Text(
      '$prefix$formatted',
      maxLines: maxLines,
      overflow: overflow,
      style: baseStyle.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
