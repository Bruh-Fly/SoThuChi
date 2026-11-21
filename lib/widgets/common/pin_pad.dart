import 'package:flutter/material.dart';

/// Bàn phím số PIN 4 ký tự dùng chung cho màn tạo/đổi PIN và màn mở khóa.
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
    final rows = <List<String>>[
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['⌫', '0', trailingKey],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            4,
            (i) => Container(
              margin: const EdgeInsets.all(10),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filledLength > i ? Colors.black87 : Colors.grey[300],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        for (final row in rows)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row
                .map(
                  (key) => SizedBox(
                    width: 76,
                    height: 66,
                    child: key.isEmpty
                        ? const SizedBox.shrink()
                        : TextButton(
                            onPressed: key == '✓'
                                ? null
                                : () => onKeyPressed(key),
                            child: Text(
                              key,
                              style: const TextStyle(
                                fontSize: 24,
                                color: Colors.black87,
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
