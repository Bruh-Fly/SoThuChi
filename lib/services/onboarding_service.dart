import 'hive_service.dart';

/// Quản lý trạng thái hoàn tất hướng dẫn khởi đầu (onboarding).
/// Người dùng cũ đã có giao dịch hoặc tài khoản sẽ tự động bỏ qua onboarding.
class OnboardingService {
  OnboardingService._();

  static const String _key = 'onboarding_completed';

  static bool get isCompleted =>
      HiveService.settings.get(_key, defaultValue: false) == true;

  static bool get shouldShow {
    if (isCompleted) return false;
    final hasData =
        HiveService.getBox().isNotEmpty ||
        HiveService.getAccountBox().isNotEmpty;
    return !hasData;
  }

  static Future<void> complete() async {
    await HiveService.settings.put(_key, true);
  }
}
