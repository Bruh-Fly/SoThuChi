import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bàn phím số PIN 4 ký tự dùng chung cho màn tạo/đổi PIN và màn mở khóa.
/// Responsive theo chiều rộng và hỗ trợ textScaler 2.0 (sửa D-08).
class PinPad extends StatelessWidget {
  final int filledLength;
  final ValueChanged<String> onKeyPressed;
  final String trailingKey;

  const PinPad({
    super.key,
    required this.filledLength,
    required this.onKeyPressed,
    this.trailingKey = '',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rows = <List<String>>[
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['⌫', '0', trailingKey],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'Đã nhập $filledLength trên 4 chữ số mã PIN',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              4,
              (i) => Container(
                margin: const EdgeInsets.all(10),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filledLength > i
                      ? scheme.onSurface
                      : scheme.outlineVariant,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final row in rows)
          Row(
            children: row
                .map(
                  (key) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: key.isEmpty
                          ? const SizedBox(height: 56)
                          : SizedBox(
                              height: 56,
                              child: Semantics(
                                button: true,
                                label: key == '⌫'
                                    ? 'Xóa một chữ số'
                                    : (key == '✓' ? 'Xác nhận' : 'Số $key'),
                                excludeSemantics: true,
                                child: TextButton(
                                  onPressed: key == '✓'
                                      ? null
                                      : () {
                                          HapticFeedback.selectionClick();
                                          onKeyPressed(key);
                                        },
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      key,
                                      style: theme.textTheme.headlineSmall,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
