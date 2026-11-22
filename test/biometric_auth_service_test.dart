import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:local_auth/local_auth.dart';
import 'package:money_checker/services/biometric_auth_service.dart';
import 'package:money_checker/services/pin_security_service.dart';

class _FakeBiometricClient implements BiometricAuthClient {
  bool supported;
  bool canCheck;
  List<BiometricType> enrolled;
  Future<bool> Function()? onAuthenticate;
  int authenticateCalls = 0;

  _FakeBiometricClient({
    this.supported = true,
    this.canCheck = true,
    this.enrolled = const [BiometricType.fingerprint],
    this.onAuthenticate,
  });

  @override
  Future<bool> isDeviceSupported() async => supported;

  @override
  Future<bool> canCheckBiometrics() async => canCheck;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => enrolled;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  }) async {
    authenticateCalls += 1;
    if (onAuthenticate != null) return onAuthenticate!();
    return true;
  }
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('biometric-test-');
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>('app_settings');
    BiometricAuthService.resetClient();
  });

  tearDown(() async {
    BiometricAuthService.resetClient();
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('mặc định TẮT, chỉ cho bật khi đã có PIN và tự tắt khi tắt PIN', () async {
    expect(BiometricAuthService.enabled, isFalse);

    // Chưa có PIN thì không cho bật
    await BiometricAuthService.setEnabled(true);
    expect(BiometricAuthService.enabled, isFalse);

    // Có PIN thì bật được
    await PinSecurityService.setPin('1234');
    await BiometricAuthService.setEnabled(true);
    expect(BiometricAuthService.enabled, isTrue);

    // Tắt PIN -> tự động tắt sinh trắc học
    await PinSecurityService.clearPin();
    expect(PinSecurityService.hasPin, isFalse);
    expect(BiometricAuthService.enabled, isFalse);

    // Bật lại PIN mới -> sinh trắc học vẫn ở trạng thái TẮT (không tự bật lại)
    await PinSecurityService.setPin('5678');
    expect(BiometricAuthService.enabled, isFalse);
  });

  test('ca không hỗ trợ (notSupported)', () async {
    BiometricAuthService.client = _FakeBiometricClient(
      supported: false,
      canCheck: false,
    );
    expect(await BiometricAuthService.isAvailable(), isFalse);
    final status = await BiometricAuthService.authenticate();
    expect(status, BiometricAuthStatus.notSupported);
  });

  test('ca chưa đăng ký sinh trắc học (notEnrolled)', () async {
    BiometricAuthService.client = _FakeBiometricClient(enrolled: const []);
    expect(await BiometricAuthService.isAvailable(), isFalse);
    final status = await BiometricAuthService.authenticate();
    expect(status, BiometricAuthStatus.notEnrolled);

    // Hoặc hệ thống ném LocalAuthExceptionCode.noBiometricsEnrolled
    BiometricAuthService.client = _FakeBiometricClient(
      onAuthenticate: () => throw const LocalAuthException(
        code: LocalAuthExceptionCode.noBiometricsEnrolled,
      ),
    );
    expect(
      await BiometricAuthService.authenticate(),
      BiometricAuthStatus.notEnrolled,
    );
  });

  test('ca xác thực thành công (success)', () async {
    await PinSecurityService.setPin('1234');
    BiometricAuthService.client = _FakeBiometricClient(
      onAuthenticate: () async => true,
    );
    expect(await BiometricAuthService.isAvailable(), isTrue);
    final status = await BiometricAuthService.authenticate();
    expect(status, BiometricAuthStatus.success);
  });

  test('ca xác thực thất bại (failed)', () async {
    BiometricAuthService.client = _FakeBiometricClient(
      onAuthenticate: () async => false,
    );
    expect(
      await BiometricAuthService.authenticate(),
      BiometricAuthStatus.failed,
    );
  });

  test('ca người dùng hủy hoặc chọn fallback PIN (cancelled)', () async {
    BiometricAuthService.client = _FakeBiometricClient(
      onAuthenticate: () => throw const LocalAuthException(
        code: LocalAuthExceptionCode.userCanceled,
      ),
    );
    expect(
      await BiometricAuthService.authenticate(),
      BiometricAuthStatus.cancelled,
    );
  });

  test('ca sinh trắc học bị khóa tạm từ hệ thống (lockedOut)', () async {
    BiometricAuthService.client = _FakeBiometricClient(
      onAuthenticate: () => throw const LocalAuthException(
        code: LocalAuthExceptionCode.temporaryLockout,
      ),
    );
    expect(
      await BiometricAuthService.authenticate(),
      BiometricAuthStatus.lockedOut,
    );
  });

  test(
    'không được lách giới hạn số lần thử / khóa tạm của PIN khi PIN đang bị khóa',
    () async {
      await PinSecurityService.setPin('1234');
      final clock = DateTime(2026, 11, 22, 9, 0, 0);
      for (var i = 0; i < PinSecurityService.maxAttemptsBeforeLock; i++) {
        await PinSecurityService.verify('0000', now: clock);
      }
      expect(PinSecurityService.lockoutRemaining(now: clock), greaterThan(Duration.zero));

      final fake = _FakeBiometricClient(onAuthenticate: () async => true);
      BiometricAuthService.client = fake;

      final status = await BiometricAuthService.authenticate(now: clock);
      expect(status, BiometricAuthStatus.lockedOut);
      // Đảm bảo không hề gọi hộp thoại sinh trắc học khi PIN đang bị khóa tạm
      expect(fake.authenticateCalls, 0);
    },
  );
}
