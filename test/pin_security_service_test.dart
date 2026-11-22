import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/services/pin_security_service.dart';
import 'package:money_checker/services/privacy_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pin-security-test-');
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>('app_settings');
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('C-02: salt dùng Random.secure đủ độ dài và không trùng lặp', () {
    final s1 = PinSecurityService.generateSecureSalt();
    final s2 = PinSecurityService.generateSecureSalt();
    expect(s1.length, greaterThanOrEqualTo(20));
    expect(s1, isNot(equals(s2)));
  });

  test(
    'C-02: giới hạn 5 lần thử sai, backoff tăng dần (30s -> 60s -> 300s) và reset khi đúng',
    () async {
      await PinSecurityService.setPin('2580');
      expect(PinSecurityService.hasPin, isTrue);

      var clock = DateTime(2026, 11, 22, 8, 0, 0);

      // 4 lần sai đầu: chưa khóa, giảm số lần còn lại 4 -> 3 -> 2 -> 1
      for (var i = 1; i <= 4; i++) {
        final r = await PinSecurityService.verify('0000', now: clock);
        expect(r.success, isFalse);
        expect(r.locked, isFalse);
        expect(r.remainingAttempts, 5 - i);
      }

      // Lần sai thứ 5: khóa 30 giây
      final r5 = await PinSecurityService.verify('0000', now: clock);
      expect(r5.success, isFalse);
      expect(r5.locked, isTrue);
      expect(r5.lockoutRemaining, const Duration(seconds: 30));

      // Trong thời gian khóa, nhập đúng PIN vẫn bị chặn
      final duringLock = await PinSecurityService.verify(
        '2580',
        now: clock.add(const Duration(seconds: 10)),
      );
      expect(duringLock.success, isFalse);
      expect(duringLock.locked, isTrue);
      expect(duringLock.lockoutRemaining, const Duration(seconds: 20));

      // Hết 30s, nhập sai lần 6 -> khóa 60 giây
      clock = clock.add(const Duration(seconds: 31));
      final r6 = await PinSecurityService.verify('1111', now: clock);
      expect(r6.locked, isTrue);
      expect(r6.lockoutRemaining, const Duration(seconds: 60));

      // Hết 60s, nhập sai lần 7 -> khóa 5 phút (300 giây)
      clock = clock.add(const Duration(seconds: 61));
      final r7 = await PinSecurityService.verify('1111', now: clock);
      expect(r7.locked, isTrue);
      expect(r7.lockoutRemaining, const Duration(minutes: 5));

      // Hết 5 phút, nhập đúng PIN -> thành công và reset bộ đếm
      clock = clock.add(const Duration(minutes: 5, seconds: 1));
      final ok = await PinSecurityService.verify('2580', now: clock);
      expect(ok.success, isTrue);
      expect(ok.locked, isFalse);
      expect(PinSecurityService.failedAttempts, 0);
      expect(PinSecurityService.lockoutRemaining(now: clock), Duration.zero);
    },
  );

  test('C-03: PrivacyService lưu và khôi phục trạng thái chế độ riêng tư', () async {
    expect(PrivacyService.enabled, isFalse);
    await PrivacyService.setEnabled(true);
    expect(PrivacyService.enabled, isTrue);
    await PrivacyService.setEnabled(false);
    expect(PrivacyService.enabled, isFalse);
  });
}
