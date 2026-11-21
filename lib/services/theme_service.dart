import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'hive_service.dart';

/// Lưu và phát sự kiện thay đổi chế độ giao diện (Sáng / Tối / Theo hệ thống).
class ThemeService {
  ThemeService._();

  static const String themeModeKey = 'theme_mode';

  static ValueListenable<Box<dynamic>> get listenable =>
      HiveService.settings.listenable(keys: [themeModeKey]);

  static ThemeMode get themeMode {
    if (!Hive.isBoxOpen('app_settings')) return ThemeMode.system;
    final raw = HiveService.settings.get(themeModeKey);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await HiveService.settings.put(themeModeKey, value);
  }

  static String labelOf(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'Sáng',
    ThemeMode.dark => 'Tối',
    ThemeMode.system => 'Theo hệ thống',
  };
}
