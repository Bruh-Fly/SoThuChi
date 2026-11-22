import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import 'hive_service.dart';
import 'pin_security_service.dart';

enum BiometricAuthStatus {
  success,
  failed,
  cancelled,
  notSupported,
  notEnrolled,
  lockedOut,
}

/// Giao diện trừu tượng mỏng bao quanh `LocalAuthentication` để kiểm thử mock đầy đủ mọi trạng thái.
abstract class BiometricAuthClient {
  Future<bool> isDeviceSupported();
  Future<bool> canCheckBiometrics();
  Future<List<BiometricType>> getAvailableBiometrics();
  Future<bool> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  });
}

class _LocalAuthClient implements BiometricAuthClient {
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<bool> isDeviceSupported() => _auth.isDeviceSupported();

  @override
  Future<bool> canCheckBiometrics() => _auth.canCheckBiometrics;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() =>
      _auth.getAvailableBiometrics();

  @override
  Future<bool> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  }) => _auth.authenticate(
    localizedReason: localizedReason,
    biometricOnly: biometricOnly,
  );
}

/// Quản lý mở khóa sinh trắc học (vân tay / khuôn mặt).
/// - Mặc định TẮT, chỉ cho bật khi đã có khóa PIN.
/// - Không bao giờ vượt qua cơ chế giới hạn số lần thử / khóa tạm của PIN.
/// - Mọi trạng thái không thành công đều quay về nhập mã PIN.
class BiometricAuthService {
  BiometricAuthService._();

  static const String _enabledKey = 'biometric_enabled';
  static bool _isAuthenticating = false;

  /// Đang mở hộp thoại sinh trắc học của hệ thống (Android/iOS sẽ phát `inactive`/`paused`).
  /// `PinLockGate` dùng cờ này để không che/khóa lại màn hình trong lúc người dùng đang quét.
  static bool get isAuthenticating => _isAuthenticating;

  static BiometricAuthClient client = _LocalAuthClient();

  static void resetClient() {
    client = _LocalAuthClient();
  }

  static bool get enabled {
    if (!PinSecurityService.hasPin) return false;
    return HiveService.settings.get(_enabledKey, defaultValue: false) == true;
  }

  static Future<void> setEnabled(bool value) async {
    if (value && !PinSecurityService.hasPin) {
      await HiveService.settings.put(_enabledKey, false);
      return;
    }
    await HiveService.settings.put(_enabledKey, value);
  }

  /// Trả về `true` khi phần cứng hỗ trợ và hệ thống cho phép kiểm tra sinh trắc học.
  static Future<bool> isDeviceCapable() async {
    try {
      final supported = await client.isDeviceSupported();
      final canCheck = await client.canCheckBiometrics();
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  /// Trả về `true` khi thiết bị hỗ trợ và người dùng đã đăng ký ít nhất 1 sinh trắc học.
  static Future<bool> isAvailable() async {
    try {
      if (!await isDeviceCapable()) return false;
      final enrolled = await client.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<BiometricAuthStatus> authenticate({
    String localizedReason =
        'Xác thực sinh trắc học để mở khóa Sổ thu chi',
    DateTime? now,
  }) async {
    // Tuyệt đối không cho sinh trắc học lách thời gian khóa tạm của PIN.
    if (PinSecurityService.lockoutRemaining(now: now) > Duration.zero) {
      return BiometricAuthStatus.lockedOut;
    }

    try {
      final supported = await client.isDeviceSupported();
      final canCheck = await client.canCheckBiometrics();
      if (!supported || !canCheck) {
        return BiometricAuthStatus.notSupported;
      }

      final enrolled = await client.getAvailableBiometrics();
      if (enrolled.isEmpty) {
        return BiometricAuthStatus.notEnrolled;
      }

      _isAuthenticating = true;
      final bool ok;
      try {
        ok = await client.authenticate(
          localizedReason: localizedReason,
          biometricOnly: true,
        );
      } finally {
        _isAuthenticating = false;
      }
      if (ok) {
        await PinSecurityService.resetLockout();
        return BiometricAuthStatus.success;
      }
      return BiometricAuthStatus.failed;
    } on LocalAuthException catch (e) {
      return _mapExceptionCode(e.code);
    } on MissingPluginException {
      return BiometricAuthStatus.notSupported;
    } on PlatformException {
      return BiometricAuthStatus.failed;
    } catch (_) {
      return BiometricAuthStatus.failed;
    }
  }

  static BiometricAuthStatus _mapExceptionCode(LocalAuthExceptionCode code) {
    switch (code) {
      case LocalAuthExceptionCode.userCanceled:
      case LocalAuthExceptionCode.systemCanceled:
      case LocalAuthExceptionCode.timeout:
      case LocalAuthExceptionCode.userRequestedFallback:
        return BiometricAuthStatus.cancelled;
      case LocalAuthExceptionCode.noBiometricsEnrolled:
      case LocalAuthExceptionCode.noCredentialsSet:
        return BiometricAuthStatus.notEnrolled;
      case LocalAuthExceptionCode.noBiometricHardware:
      case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
      case LocalAuthExceptionCode.uiUnavailable:
        return BiometricAuthStatus.notSupported;
      case LocalAuthExceptionCode.temporaryLockout:
      case LocalAuthExceptionCode.biometricLockout:
        return BiometricAuthStatus.lockedOut;
      case LocalAuthExceptionCode.authInProgress:
      case LocalAuthExceptionCode.deviceError:
      case LocalAuthExceptionCode.unknownError:
        return BiometricAuthStatus.failed;
    }
  }

  static String? messageFor(BiometricAuthStatus status) {
    switch (status) {
      case BiometricAuthStatus.success:
        return null;
      case BiometricAuthStatus.cancelled:
        return 'Đã hủy xác thực sinh trắc học. Vui lòng nhập mã PIN.';
      case BiometricAuthStatus.notEnrolled:
        return 'Thiết bị chưa đăng ký vân tay/khuôn mặt. Vui lòng nhập mã PIN.';
      case BiometricAuthStatus.notSupported:
        return 'Thiết bị không hỗ trợ sinh trắc học. Vui lòng nhập mã PIN.';
      case BiometricAuthStatus.lockedOut:
        return 'Sinh trắc học đang tạm khóa. Vui lòng nhập mã PIN.';
      case BiometricAuthStatus.failed:
        return 'Xác thực sinh trắc học không thành công. Vui lòng nhập mã PIN.';
    }
  }
}
