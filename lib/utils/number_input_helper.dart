import 'package:intl/intl.dart';

final NumberFormat _decimalDisplayFmt = NumberFormat('#,##0.##', 'vi_VN');

/// Định dạng số tiền để đưa vào ô nhập/bàn phím khi sửa mà không làm mất phần thập phân.
/// Ví dụ: 100.0 -> "100", 12.5 -> "12.5", 12.50 -> "12.5".
String formatEditableAmount(double value) {
  if (!value.isFinite) return '0';
  if (value == value.truncateToDouble()) {
    return value.truncate().toString();
  }
  final text = value.toString();
  if (text.contains('.') && !text.contains('e') && !text.contains('E')) {
    return text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return text;
}

/// Hiển thị số tiền trên panel nhập liệu, giữ nguyên phần thập phân nếu có.
String formatDisplayAmount(double value) {
  if (!value.isFinite) return '0';
  return _decimalDisplayFmt.format(value);
}

/// Phân tích chuỗi số tiền người dùng nhập (hỗ trợ cả dấu phân tách hàng nghìn và thập phân).
/// Khắc phục lỗi A-10: không xóa nhầm dấu thập phân trong "100.0" hay "12.5".
double? parseEditableAmount(String raw) {
  final cleaned = raw.trim().replaceAll(' ', '');
  if (cleaned.isEmpty) return null;

  final isNegative = cleaned.startsWith('-');
  final unsigned = isNegative ? cleaned.substring(1) : cleaned;
  if (unsigned.isEmpty) return null;

  final dotCount = '.'.allMatches(unsigned).length;
  final commaCount = ','.allMatches(unsigned).length;

  String normalized;
  if (dotCount > 0 && commaCount > 0) {
    // Dấu xuất hiện sau cùng là dấu thập phân; dấu còn lại là phân tách hàng nghìn.
    if (unsigned.lastIndexOf('.') > unsigned.lastIndexOf(',')) {
      normalized = unsigned.replaceAll(',', '');
    } else {
      normalized = unsigned.replaceAll('.', '').replaceAll(',', '.');
    }
  } else if (dotCount > 1) {
    normalized = unsigned.replaceAll('.', '');
  } else if (commaCount > 1) {
    normalized = unsigned.replaceAll(',', '');
  } else if (dotCount == 1) {
    final parts = unsigned.split('.');
    final intPart = parts[0];
    final fracPart = parts[1];
    // "1.000" / "100.000" -> hàng nghìn; "100.0", "12.5", "0.125" -> thập phân.
    final isThousands =
        fracPart.length == 3 && intPart.isNotEmpty && intPart != '0';
    normalized = isThousands ? '$intPart$fracPart' : unsigned;
  } else if (commaCount == 1) {
    final parts = unsigned.split(',');
    final intPart = parts[0];
    final fracPart = parts[1];
    final isThousands =
        fracPart.length == 3 && intPart.isNotEmpty && intPart != '0';
    normalized = isThousands ? '$intPart$fracPart' : '$intPart.$fracPart';
  } else {
    normalized = unsigned;
  }

  final parsed = double.tryParse(normalized);
  if (parsed == null || !parsed.isFinite) return null;
  return isNegative ? -parsed : parsed;
}

/// Xử lý một phím bấm trên bàn phím nhập tiền, tôn trọng [maxDecimals] của tiền tệ.
String applyKeypadInput(
  String current,
  String key, {
  required int maxDecimals,
  int maxIntegerDigits = 10,
}) {
  if (key == 'C') return '0';
  if (key == '⌫') {
    if (current.length <= 1) return '0';
    final next = current.substring(0, current.length - 1);
    return next.isEmpty ? '0' : next;
  }

  if (key == '.') {
    if (maxDecimals <= 0 || current.contains('.')) return current;
    return '$current.';
  }

  if (key == '00' || key == '000') {
    if (current == '0') return current;
    if (current.contains('.')) {
      final parts = current.split('.');
      final remaining = maxDecimals - parts[1].length;
      if (remaining <= 0) return current;
      final toAdd = key.length <= remaining ? key : key.substring(0, remaining);
      return '$current$toAdd';
    }
    if (current.length + key.length > maxIntegerDigits) return current;
    return '$current$key';
  }

  // Phím chữ số đơn '0'..'9'
  if (current.contains('.')) {
    final parts = current.split('.');
    if (parts[1].length >= maxDecimals) return current;
    return '$current$key';
  }
  if (current == '0') return key;
  if (current.length >= maxIntegerDigits) return current;
  return '$current$key';
}
