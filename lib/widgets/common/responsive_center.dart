import 'package:flutter/material.dart';

/// Giới hạn chiều rộng nội dung trên tablet / màn hình gập / xoay ngang (>= 720dp)
/// mà vẫn giữ nguyên full-width trên điện thoại (H-01).
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 720});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
