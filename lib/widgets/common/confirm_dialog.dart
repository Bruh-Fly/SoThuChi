import 'package:flutter/material.dart';

/// Hộp thoại xác nhận dùng chung cho các thao tác xóa/thay thế quan trọng.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String content,
  String cancelLabel = 'Hủy',
  String confirmLabel = 'Xóa',
  bool isDestructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            confirmLabel,
            style: isDestructive
                ? TextStyle(color: Theme.of(ctx).colorScheme.error)
                : null,
          ),
        ),
      ],
    ),
  );
  return result == true;
}
