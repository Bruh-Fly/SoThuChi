import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'hive_service.dart';
import 'pin_security_service.dart';

/// Quản lý chế độ riêng tư: che màn hình khi chuyển đa nhiệm và bật `FLAG_SECURE`
/// chặn chụp/quay màn hình trên Android thông qua MethodChannel native (không cần package ngoài).
class PrivacyService {
  PrivacyService._();

  static const String _key = 'privacy_screen_enabled';
  static const MethodChannel _channel = MethodChannel(
    'com.money_checker/security',
  );

  static ValueListenable<Box<dynamic>> get listenable =>
      HiveService.settings.listenable(keys: const [_key]);

  static bool get enabled =>
      HiveService.settings.get(_key, defaultValue: false) == true;

  static Future<void> setEnabled(bool value) async {
    await HiveService.settings.put(_key, value);
    await syncPlatformFlag();
  }

  /// Đồng bộ `FLAG_SECURE` trên Android (bật khi người dùng bật chế độ riêng tư hoặc bật PIN).
  static Future<void> syncPlatformFlag() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final secure = enabled || PinSecurityService.hasPin;
    try {
      await _channel.invokeMethod<void>('setSecureFlag', {'enabled': secure});
    } on MissingPluginException {
      // Môi trường unit/widget test không đăng ký channel Android native.
    } on PlatformException {
      // Không làm crash ứng dụng nếu thiết bị từ chối thay đổi flag.
    }
  }
}
