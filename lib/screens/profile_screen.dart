import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_checker/screens/account_screen.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';
import 'package:money_checker/screens/search_screen.dart';
import 'package:money_checker/services/backup_service.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/screens/category_settings_screen.dart';
import 'package:money_checker/services/category_service.dart';
import 'package:money_checker/utils/currency_data.dart';
import 'package:money_checker/utils/error_logger.dart';
import 'package:money_checker/utils/number_input_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;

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
              child: const Text(
                'Thay thế toàn bộ',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
      if (mode == null || !mounted) return;

      if (mode == RestoreMode.replace) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Xác nhận thay thế dữ liệu'),
            content: const Text(
              'Toàn bộ giao dịch, tài khoản, danh mục và ngân sách hiện tại sẽ bị thay thế bằng bản sao lưu này. '
              'Ứng dụng sẽ tự động tạo bản sao lưu dự phòng dữ liệu hiện tại trước khi ghi.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Thay thế',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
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
      _showMessage('Không thể khôi phục dữ liệu. Dữ liệu cũ vẫn được giữ nguyên.');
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
    final picked = await Navigator.push<CurrencyInfo>(
      context,
      MaterialPageRoute(
        builder: (_) => CurrencyPickerScreen(selected: current),
      ),
    );
    if (picked == null || picked.code == current || !mounted) return;
    await CurrencyService.setPrimaryCurrency(picked.code);
    if (mounted) {
      setState(() {});
      _showMessage('Đã đổi tiền tệ chính sang ${picked.code} (${picked.symbol}).');
    }
  }

  Future<void> _manageExchangeRates() async {
    final primary = CurrencyService.primaryCurrency;
    final accountCodes = HiveService.getAccountBox().values
        .map((a) => a.currencyCode.toUpperCase())
        .toSet();
    final codes = <String>{
      ...accountCodes,
      'USD',
      'EUR',
      'GBP',
      'VND',
      'JPY',
      'KRW',
      'SGD',
      'THB',
      'AUD',
      'CNY',
    }..remove(primary);
    final sortedCodes = codes.toList()..sort();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetCtx).height * .72,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    children: [
                      Text(
                        'Tỷ giá tham khảo → $primary',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Chạm vào từng loại tiền để nhập tỷ giá thực tế của bạn.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    itemCount: sortedCodes.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final code = sortedCodes[index];
                      final info = currencyInfo(code);
                      final rate = CurrencyService.exchangeRate(
                        from: code,
                        to: primary,
                      );
                      final isCustom = CurrencyService.hasCustomRate(code);
                      return ListTile(
                        title: Text('$code (${info.symbol}) · ${info.name}'),
                        subtitle: Text(
                          '1 $code = ${CurrencyService.format(rate, currencyCode: primary)}'
                          '${isCustom ? ' · Tùy chỉnh' : ' · Tham khảo'}',
                        ),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () async {
                          final controller = TextEditingController(
                            text: formatEditableAmount(
                              CurrencyService.round(rate, primary),
                            ),
                          );
                          final action = await showDialog<String>(
                            context: sheetCtx,
                            builder: (dialogCtx) => AlertDialog(
                              title: Text('Tỷ giá 1 $code sang $primary'),
                              content: TextField(
                                controller: controller,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: '1 $code bằng bao nhiêu $primary',
                                  suffixText: primary,
                                ),
                              ),
                              actions: [
                                if (isCustom)
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogCtx, 'reset'),
                                    child: const Text('Mặc định'),
                                  ),
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogCtx),
                                  child: const Text('Hủy'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogCtx, 'save'),
                                  child: const Text('Lưu'),
                                ),
                              ],
                            ),
                          );
                          final text = controller.text;
                          controller.dispose();
                          if (action == 'reset') {
                            await CurrencyService.removeCustomRate(code);
                            setSheetState(() {});
                          } else if (action == 'save') {
                            final parsed = parseEditableAmount(text);
                            if (parsed != null && parsed > 0) {
                              await CurrencyService.setCustomRateToPrimary(
                                code,
                                parsed,
                              );
                              setSheetState(() {});
                            } else if (mounted) {
                              _showMessage('Vui lòng nhập tỷ giá lớn hơn 0.');
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _changePin(bool enabled) async {
    if (enabled) {
      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => const PinEntryScreen(title: 'Nhập PIN hiện tại'),
        ),
      );
      if (verified != true || !mounted) return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PinManagementScreen(enabled: enabled)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _disablePin() async {
    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const PinEntryScreen(title: 'Xác nhận PIN'),
      ),
    );
    if (verified != true) return;
    await HiveService.settings.delete('pin_hash');
    await HiveService.settings.delete('pin_salt');
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasPin = HiveService.settings.get('pin_hash') is String;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD740),
        title: const Text(
          'Tôi',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xFFFFF1B8),
                  child: Icon(Icons.person, size: 30, color: Colors.black87),
                ),
                SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Money Checker',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Quản lý chi tiêu cá nhân',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.search),
                  title: const Text('Tìm kiếm giao dịch'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Quản lý danh mục'),
                  subtitle: Text('${CategoryService.all.length} danh mục'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CategorySettingsScreen(),
                    ),
                  ),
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
            color: Colors.white,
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
            color: Colors.white,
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
                    activeTrackColor: const Color(0xFFFFD740),
                    onChanged: (_) => _changePin(hasPin),
                  ),
                ),
                if (hasPin)
                  ListTile(
                    leading: const Icon(Icons.lock_open),
                    title: const Text('Tắt khóa PIN'),
                    onTap: _disablePin,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
