import 'package:flutter/material.dart';

/// Quy chuẩn thời lượng chuyển động (150–300ms) và tôn trọng chế độ giảm chuyển động
/// (`MediaQuery.disableAnimationsOf(context)`).
class MotionUtils {
  MotionUtils._();

  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration emphasis = Duration(milliseconds: 280);

  /// Trả về `Duration.zero` khi người dùng bật "Giảm chuyển động" của hệ thống.
  static Duration of(BuildContext context, [Duration normal = medium]) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return normal;
  }

  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}
