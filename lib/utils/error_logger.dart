import 'package:flutter/foundation.dart';

/// Ghi log lỗi kỹ thuật riêng (chỉ trong chế độ debug) để không lộ chi tiết thô ra UI.
class ErrorLogger {
  ErrorLogger._();

  static void log(String context, Object error, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[$context] $error');
      if (stackTrace != null) {
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }
}
