import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_checker/app_routes.dart';
import 'package:money_checker/l10n/app_localizations.dart';
import 'package:money_checker/services/backup_service.dart';
import 'package:money_checker/services/biometric_auth_service.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/services/locale_service.dart';
import 'package:money_checker/services/pin_security_service.dart';
import 'package:money_checker/services/privacy_service.dart';
import 'package:money_checker/services/theme_service.dart';
import 'package:money_checker/theme/app_colors.dart';
import 'package:money_checker/utils/currency_data.dart';
import 'package:money_checker/utils/error_logger.dart';
import 'package:money_checker/widgets/common/confirm_dialog.dart';
import 'package:money_checker/widgets/settings/exchange_rates_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;
  bool _biometricSupported = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricSupport();
  }

  Future<void> _loadBiometricSupport() async {
    final supported = await BiometricAuthService.isDeviceCapable();
    if (mounted) setState(() => _biometricSupported = supported);
  }

  Future<void> _toggleBiometric(bool value) async {
    if (!value) {
      await BiometricAuthService.setEnabled(false);
      if (mounted) setState(() {});
      return;
    }
    final status = await BiometricAuthService.authenticate(
      localizedReason: 'Xác thực để bật mở khóa bằng sinh trắc học',
    );
    if (status == BiometricAuthStatus.success) {
      await BiometricAuthService.setEnabled(true);
      if (!mounted) return;
      setState(() {});
      _showMessage('Đã bật mở khóa bằng sinh trắc học.');
    } else {
      if (!mounted) return;
      final msg = BiometricAuthService.messageFor(status);
      if (msg != null) _showMessage(msg);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _exportBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await BackupService.exportAndShare();
      _showMessage('Đã tạo tệp sao lưu JSON.');
    } catch (error, stackTrace) {
      ErrorLogger.log('ProfileScreen.exportBackup', error, stackTrace);
      _showMessage('Không thể xuất bản sao lưu. Vui lòng thử lại.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final payload = await BackupService.pickAndParseBackupFile();
      if (payload == null || !mounted) return;

      final mode = await showDialog<RestoreMode>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Chọn cách khôi phục'),
          content: Text(
            'Tệp sao lưu hợp lệ (v${payload.schemaVersion}):\n'
            '• ${payload.expenses.length} giao dịch\n'
            '• ${payload.accounts.length} tài khoản\n'
            '• ${payload.categories.length} danh mục\n'
            '• ${payload.budgets.length} ngân sách\n\n'
            'Bạn muốn gộp thêm hay thay thế toàn bộ dữ liệu hiện tại?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, RestoreMode.merge),
              child: const Text('Gộp (bỏ trùng)'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, RestoreMode.replace),
              child: Text(
                'Thay thế toàn bộ',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
              ),
            ),
          ],
        ),
      );
      if (mode == null || !mounted) return;

      if (mode == RestoreMode.replace) {
        final confirmed = await showConfirmDialog(
          context,
          title: 'Xác nhận thay thế dữ liệu',
          content:
              'Toàn bộ giao dịch, tài khoản, danh mục và ngân sách hiện tại sẽ bị thay thế bằng bản sao lưu này. '
              'Ứng dụng sẽ tự động tạo bản sao lưu dự phòng dữ liệu hiện tại trước khi ghi.',
          confirmLabel: 'Thay thế',
        );
        if (!confirmed || !mounted) return;
      }

      final result = await BackupService.restore(payload, mode: mode);
      if (mode == RestoreMode.replace) {
        _showMessage(
          'Đã khôi phục ${result.expensesAdded} giao dịch và ${result.accountsAdded} tài khoản.',
        );
      } else {
        _showMessage(
          'Đã gộp thêm ${result.expensesAdded} giao dịch, ${result.accountsAdded} tài khoản '
          '(bỏ qua ${result.skippedDuplicates} mục trùng).',
        );
      }
    } on BackupValidationException catch (error) {
      _showMessage(error.message);
    } catch (error, stackTrace) {
      ErrorLogger.log('ProfileScreen.importBackup', error, stackTrace);
      _showMessage(
        'Không thể khôi phục dữ liệu. Dữ liệu cũ vẫn được giữ nguyên.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _lastBackupLabel() {
    final raw = HiveService.settings.get(BackupService.lastBackupAtKey);
    if (raw is! String) return 'Chưa từng sao lưu';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return 'Chưa từng sao lưu';
    return 'Gần nhất: ${DateFormat('dd/MM/yyyy HH:mm').format(parsed.toLocal())}';
  }

  Future<void> _pickPrimaryCurrency() async {
    final current = CurrencyService.primaryCurrency;
    final picked = await Navigator.pushNamed(
      context,
      AppRoutes.currencyPicker,
      arguments: CurrencyPickerArgs(selected: current),
    );
    if (picked is! CurrencyInfo || picked.code == current || !mounted) return;
    await CurrencyService.setPrimaryCurrency(picked.code);
    if (mounted) {
      setState(() {});
      _showMessage(
        'Đã đổi tiền tệ chính sang ${picked.code} (${picked.symbol}).',
      );
    }
  }

  Future<void> _manageExchangeRates() async {
    await showExchangeRatesSheet(context, onMessage: _showMessage);
    if (mounted) setState(() {});
  }

  Future<void> _pickThemeMode() async {
    final current = ThemeService.themeMode;
    final picked = await showDialog<ThemeMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Giao diện'),
        children: [
          for (final mode in [
            ThemeMode.system,
            ThemeMode.light,
            ThemeMode.dark,
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, mode),
              child: Row(
                children: [
                  Expanded(child: Text(ThemeService.labelOf(mode))),
                  if (mode == current)
                    Icon(Icons.check, color: ctx.appColors.income),
                ],
              ),
            ),
        ],
      ),
    );
    if (picked != null && picked != current) {
      await ThemeService.setThemeMode(picked);
      if (mounted) setState(() {});
    }
  }

  Future<void> _changePin(bool enabled) async {
    if (enabled) {
      final verified = await Navigator.pushNamed(
        context,
        AppRoutes.pinEntry,
        arguments: const PinEntryArgs(title: 'Nhập PIN hiện tại'),
      );
      if (verified != true || !mounted) return;
    }
    await Navigator.pushNamed(
      context,
      AppRoutes.pinManagement,
      arguments: PinManagementArgs(enabled: enabled),
    );
    await PrivacyService.syncPlatformFlag();
    if (mounted) setState(() {});
  }

  Future<void> _pickLanguage() async {
    final current = LocaleService.languageCode;
    final options = <(String, String)>[
      (LocaleService.codeVi, 'Tiếng Việt'),
      (LocaleService.codeEn, 'English'),
      (LocaleService.codeSystem, 'Theo hệ thống'),
    ];
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                AppLocalizations.of(ctx)?.settingsLanguage ?? 'Ngôn ngữ',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            const Divider(height: 1),
            for (final (code, label) in options)
              ListTile(
                title: Text(label),
                trailing: current == code ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, code),
              ),
          ],
        ),
      ),
    );
    if (chosen != null) {
      await LocaleService.setLanguageCode(chosen);
      if (mounted) setState(() {});
    }
  }

  Future<void> _disablePin() async {
    final verified = await Navigator.pushNamed(
      context,
      AppRoutes.pinEntry,
      arguments: const PinEntryArgs(title: 'Xác nhận PIN'),
    );
    if (verified != true) return;
    await PinSecurityService.clearPin();
    await PrivacyService.syncPlatformFlag();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasPin = PinSecurityService.hasPin;
    final privacyEnabled = PrivacyService.enabled;
    final currentThemeMode = ThemeService.themeMode;

    return Scaffold(
      appBar: AppBar(title: const Text('Tôi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Money Checker',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'Quản lý chi tiêu cá nhân',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.search),
                  title: const Text('Tìm kiếm giao dịch'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.search),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Quản lý danh mục'),
                  subtitle: Text('${CategoryService.all.length} danh mục'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.categorySettings),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: Text(
                    AppLocalizations.of(context)?.settingsAppearance ??
                        'Giao diện',
                  ),
                  subtitle: Text(ThemeService.labelOf(currentThemeMode)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _pickThemeMode,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(
                    AppLocalizations.of(context)?.settingsLanguage ??
                        'Ngôn ngữ',
                  ),
                  subtitle: Text(
                    LocaleService.labelOf(LocaleService.languageCode),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _pickLanguage,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Tiền tệ chính'),
                  subtitle: Text(
                    '${CurrencyService.primaryCurrency} (${currencyInfo(CurrencyService.primaryCurrency).symbol})',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _pickPrimaryCurrency,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune),
                  title: const Text('Tỷ giá tham khảo'),
                  subtitle: const Text('Chỉnh tay tỷ giá quy đổi ngoại tệ'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _manageExchangeRates,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Sao lưu dữ liệu (JSON)'),
                  subtitle: Text(_lastBackupLabel()),
                  trailing: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _busy ? null : _exportBackup,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_outlined),
                  title: const Text('Khôi phục dữ liệu (JSON)'),
                  subtitle: const Text('Hỗ trợ gộp hoặc thay thế an toàn'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _busy ? null : _importBackup,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(hasPin ? 'Đổi mã PIN' : 'Bật khóa PIN'),
                  subtitle: Text(
                    hasPin
                        ? 'Yêu cầu PIN khi mở lại ứng dụng'
                        : 'Khóa ứng dụng bằng mã PIN',
                  ),
                  trailing: Switch(
                    value: hasPin,
                    onChanged: (_) => _changePin(hasPin),
                  ),
                ),
                if (hasPin && _biometricSupported) ...[
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.fingerprint),
                    title: const Text('Mở khóa bằng vân tay / khuôn mặt'),
                    subtitle: const Text(
                      'Mở khóa nhanh bằng sinh trắc học, luôn hỗ trợ dự phòng bằng mã PIN',
                    ),
                    value: BiometricAuthService.enabled,
                    onChanged: _toggleBiometric,
                  ),
                ],
                if (hasPin)
                  ListTile(
                    leading: const Icon(Icons.lock_open),
                    title: const Text('Tắt khóa PIN'),
                    onTap: _disablePin,
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Chế độ riêng tư'),
                  subtitle: const Text(
                    'Che màn hình khi đa nhiệm & chặn chụp màn hình (Android)',
                  ),
                  value: privacyEnabled,
                  onChanged: (value) async {
                    await PrivacyService.setEnabled(value);
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Giới thiệu & Quyền riêng tư'),
              subtitle: const Text('Phiên bản 1.0.0 • Chính sách dữ liệu ngoại tuyến'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, AppRoutes.aboutPrivacy),
            ),
          ),
        ],
      ),
    );
  }
}
