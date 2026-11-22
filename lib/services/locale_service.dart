import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'hive_service.dart';

/// Quản lý ngôn ngữ ứng dụng (vi / en / system) lưu bền vững trong `app_settings`.
class LocaleService {
  LocaleService._();

  static const String _key = 'app_locale';
  static const String codeSystem = 'system';
  static const String codeVi = 'vi';
  static const String codeEn = 'en';

  static ValueListenable<Box<dynamic>> get listenable =>
      HiveService.settings.listenable(keys: const [_key]);

  /// Trả về mã đang lưu: `'vi'` (mặc định), `'en'`, hoặc `'system'`.
  static String get languageCode {
    final raw = HiveService.settings.get(_key) as String?;
    if (raw == codeEn || raw == codeSystem || raw == codeVi) return raw!;
    return codeVi;
  }

  /// Trả về `Locale` để truyền cho `MaterialApp.locale` (`null` = theo hệ thống).
  static Locale? get locale {
    switch (languageCode) {
      case codeSystem:
        return null;
      case codeEn:
        return const Locale('en');
      case codeVi:
      default:
        return const Locale('vi');
    }
  }

  static String labelOf(String code) {
    switch (code) {
      case codeEn:
        return 'English';
      case codeSystem:
        return 'Theo hệ thống';
      case codeVi:
      default:
        return 'Tiếng Việt';
    }
  }

  static Future<void> setLanguageCode(String code) async {
    final normalized = (code == codeEn || code == codeSystem) ? code : codeVi;
    await HiveService.settings.put(_key, normalized);
  }
}
