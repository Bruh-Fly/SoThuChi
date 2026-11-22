import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'biometric_auth_service.dart';
import 'hive_service.dart';

class PinVerifyResult {
  final bool success;
  final bool locked;
  final int remainingAttempts;
  final Duration lockoutRemaining;

  const PinVerifyResult({
    required this.success,
    required this.locked,
    required this.remainingAttempts,
    required this.lockoutRemaining,
  });
}

/// Quản lý băm PIN với salt ngẫu nhiên mật mã (`Random.secure`),
/// giới hạn số lần nhập sai (tối đa 5 lần trước khi khóa tạm) và exponential backoff.
class PinSecurityService {
  PinSecurityService._();

  static const String _hashKey = 'pin_hash';
  static const String _saltKey = 'pin_salt';
  static const String _attemptsKey = 'pin_failed_attempts';
  static const String _lockedUntilKey = 'pin_locked_until_ms';

  static const int maxAttemptsBeforeLock = 5;

  static bool get hasPin => HiveService.settings.get(_hashKey) is String;

  static int get failedAttempts =>
      (HiveService.settings.get(_attemptsKey, defaultValue: 0) as int?) ?? 0;

  static String generateSecureSalt({int byteLength = 16}) {
    final random = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPin(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  static Future<void> setPin(String pin) async {
    final salt = generateSecureSalt();
    await HiveService.settings.put(_saltKey, salt);
    await HiveService.settings.put(_hashKey, hashPin(pin, salt));
    await resetLockout();
  }

  static Future<void> clearPin() async {
    await HiveService.settings.delete(_hashKey);
    await HiveService.settings.delete(_saltKey);
    await BiometricAuthService.setEnabled(false);
    await resetLockout();
  }

  static Future<void> resetLockout() async {
    await HiveService.settings.delete(_attemptsKey);
    await HiveService.settings.delete(_lockedUntilKey);
  }

  static Duration lockoutRemaining({DateTime? now}) {
    final lockedUntilMs = HiveService.settings.get(_lockedUntilKey) as int?;
    if (lockedUntilMs == null) return Duration.zero;
    final current = now ?? DateTime.now();
    final remainingMs = lockedUntilMs - current.millisecondsSinceEpoch;
    if (remainingMs <= 0) return Duration.zero;
    return Duration(milliseconds: remainingMs);
  }

  static Duration _backoffForAttempts(int attempts) {
    if (attempts < maxAttemptsBeforeLock) return Duration.zero;
    if (attempts == maxAttemptsBeforeLock) return const Duration(seconds: 30);
    if (attempts == maxAttemptsBeforeLock + 1) {
      return const Duration(seconds: 60);
    }
    return const Duration(minutes: 5);
  }

  static Future<PinVerifyResult> verify(String pin, {DateTime? now}) async {
    final current = now ?? DateTime.now();
    final activeLock = lockoutRemaining(now: current);
    if (activeLock > Duration.zero) {
      return PinVerifyResult(
        success: false,
        locked: true,
        remainingAttempts: 0,
        lockoutRemaining: activeLock,
      );
    }

    final salt = HiveService.settings.get(_saltKey, defaultValue: '') as String;
    final expected = HiveService.settings.get(_hashKey);
    if (expected is String && expected == hashPin(pin, salt)) {
      await resetLockout();
      return const PinVerifyResult(
        success: true,
        locked: false,
        remainingAttempts: maxAttemptsBeforeLock,
        lockoutRemaining: Duration.zero,
      );
    }

    final nextAttempts = failedAttempts + 1;
    await HiveService.settings.put(_attemptsKey, nextAttempts);

    final backoff = _backoffForAttempts(nextAttempts);
    if (backoff > Duration.zero) {
      final untilMs = current.add(backoff).millisecondsSinceEpoch;
      await HiveService.settings.put(_lockedUntilKey, untilMs);
      return PinVerifyResult(
        success: false,
        locked: true,
        remainingAttempts: 0,
        lockoutRemaining: backoff,
      );
    }

    return PinVerifyResult(
      success: false,
      locked: false,
      remainingAttempts: maxAttemptsBeforeLock - nextAttempts,
      lockoutRemaining: Duration.zero,
    );
  }
}
