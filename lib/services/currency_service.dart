import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../utils/currency_data.dart';
import 'hive_service.dart';

/// Quản lý tiền tệ chính, tỷ giá tham khảo (mặc định + tùy chỉnh tay),
/// làm tròn theo [CurrencyInfo.decimalDigits] và định dạng tiền tệ thống nhất.
class CurrencyService {
  CurrencyService._();

  static const String primaryCurrencyKey = 'primary_currency';
  static const String customRatesKey = 'custom_exchange_rates';
  static const String defaultPrimaryCurrency = 'VND';

  static final Map<int, NumberFormat> _formatsByDigits = <int, NumberFormat>{
    0: NumberFormat('#,##0', 'vi_VN'),
    2: NumberFormat('#,##0.##', 'vi_VN'),
    3: NumberFormat('#,##0.###', 'vi_VN'),
  };
  static final NumberFormat _compactDecimalFmt = NumberFormat('0.00', 'vi_VN');

  static ValueListenable<Box<dynamic>> get listenable => HiveService.settings
      .listenable(keys: [primaryCurrencyKey, customRatesKey]);

  /// Tiền tệ chính của ứng dụng (mặc định VND).
  static String get primaryCurrency {
    if (!Hive.isBoxOpen('app_settings')) return defaultPrimaryCurrency;
    final stored = HiveService.settings.get(primaryCurrencyKey);
    if (stored is String && stored.trim().isNotEmpty) {
      return stored.trim().toUpperCase();
    }
    return defaultPrimaryCurrency;
  }

  static Future<void> setPrimaryCurrency(String code) async {
    await HiveService.settings.put(
      primaryCurrencyKey,
      code.trim().toUpperCase(),
    );
  }

  /// Bản đồ tỷ giá tùy chỉnh của người dùng (1 đơn vị tiền = bao nhiêu USD).
  static Map<String, double> get customRates {
    if (!Hive.isBoxOpen('app_settings')) return const {};
    final raw = HiveService.settings.get(customRatesKey);
    if (raw is! Map) return const {};
    final result = <String, double>{};
    for (final entry in raw.entries) {
      final k = entry.key;
      final v = entry.value;
      if (k is String && v is num && v.toDouble() > 0 && v.toDouble().isFinite) {
        result[k.toUpperCase()] = v.toDouble();
      }
    }
    return result;
  }

  /// Lưu tỷ giá tùy chỉnh: 1 [code] = [rateInPrimary] đơn vị [primaryCurrency].
  static Future<void> setCustomRateToPrimary(
    String code,
    double rateInPrimary,
  ) async {
    if (rateInPrimary <= 0 || !rateInPrimary.isFinite) {
      throw ArgumentError('Tỷ giá phải lớn hơn 0.');
    }
    final upper = code.trim().toUpperCase();
    final primary = primaryCurrency;
    if (upper == primary) return;
    final primaryUsdRate = rateToUsd(primary);
    final usdRate = rateInPrimary * primaryUsdRate;
    final next = Map<String, double>.from(customRates);
    next[upper] = usdRate;
    await HiveService.settings.put(customRatesKey, next);
  }

  static Future<void> removeCustomRate(String code) async {
    final next = Map<String, double>.from(customRates);
    next.remove(code.trim().toUpperCase());
    await HiveService.settings.put(customRatesKey, next);
  }

  static bool hasCustomRate(String code) =>
      customRates.containsKey(code.trim().toUpperCase());

  static bool hasRate(String code) {
    final upper = code.trim().toUpperCase();
    return customRates.containsKey(upper) || hasCurrencyRate(upper);
  }

  /// 1 đơn vị [code] = bao nhiêu USD (ưu tiên tỷ giá tùy chỉnh).
  static double rateToUsd(String code) {
    final upper = code.trim().toUpperCase();
    return customRates[upper] ?? currencyInfo(upper).usdRate;
  }

  /// 1 đơn vị [from] = bao nhiêu [to].
  static double exchangeRate({required String from, required String to}) {
    final f = from.trim().toUpperCase();
    final t = to.trim().toUpperCase();
    if (f == t) return 1.0;
    return rateToUsd(f) / rateToUsd(t);
  }

  /// Mã tiền hiệu lực cho giao dịch (nếu giao dịch cũ chưa gắn ví thì dùng tiền tệ chính).
  static String effectiveCode(String? code) {
    if (code == null || code.trim().isEmpty) return primaryCurrency;
    return code.trim().toUpperCase();
  }

  /// Làm tròn chính xác theo [CurrencyInfo.decimalDigits], triệt tiêu sai số dấu phẩy động.
  static double round(double value, [String? currencyCode]) {
    if (!value.isFinite) return 0.0;
    final digits = currencyInfo(effectiveCode(currencyCode)).decimalDigits;
    if (digits <= 0) {
      final rounded = value.roundToDouble();
      return rounded == 0 ? 0.0 : rounded;
    }
    final factor = math.pow(10, digits).toDouble();
    final rounded = (value * factor).roundToDouble() / factor;
    return rounded == 0 ? 0.0 : rounded;
  }

  /// Cộng hai số tiền cùng loại tiền tệ với làm tròn chuẩn.
  static double add(double a, double b, [String? currencyCode]) =>
      round(a + b, currencyCode);

  /// Trừ hai số tiền cùng loại tiền tệ với làm tròn chuẩn.
  static double subtract(double a, double b, [String? currencyCode]) =>
      round(a - b, currencyCode);

  /// Quy đổi [amount] từ [from] sang [to] và làm tròn theo [decimalDigits] của [to].
  static double convert(
    double amount, {
    required String from,
    required String to,
  }) {
    final f = effectiveCode(from);
    final t = effectiveCode(to);
    if (f == t) return round(amount, t);
    final converted = amount * exchangeRate(from: f, to: t);
    return round(converted, t);
  }

  /// Quy đổi về tiền tệ chính hiện tại.
  static double toPrimary(double amount, {String? from}) =>
      convert(amount, from: effectiveCode(from), to: primaryCurrency);

  /// Định dạng số tiền theo đúng [decimalDigits] và ký hiệu tiền tệ.
  static String format(
    double amount, {
    String? currencyCode,
    bool showSymbol = true,
  }) {
    final code = effectiveCode(currencyCode);
    final info = currencyInfo(code);
    final rounded = round(amount, code);
    final fmt =
        _formatsByDigits[info.decimalDigits] ??
        NumberFormat('#,##0.##', 'vi_VN');
    final numberText = fmt.format(rounded);
    if (!showSymbol) return numberText;
    return '$numberText ${info.symbol}';
  }

  /// Định dạng rút gọn (hỗ trợ cả số âm lẫn số dương), ví dụ 2,18 triệu ₫.
  static String formatCompact(double amount, {String? currencyCode}) {
    final code = effectiveCode(currencyCode);
    final info = currencyInfo(code);
    final abs = amount.abs();
    if (abs >= 1000000) {
      final sign = amount < 0 ? '-' : '';
      return '$sign${_compactDecimalFmt.format(abs / 1000000)} tr ${info.symbol}';
    }
    return format(amount, currencyCode: code);
  }
}
