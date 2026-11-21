import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/accounts/account_icon_catalog.dart';
import '../models/account.dart';
import '../services/account_transaction_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../theme/app_colors.dart';
import '../utils/currency_data.dart';
import '../utils/number_input_helper.dart';

const List<String> kAccountTypes = <String>[
  'Mặc định',
  'Tiền mặt',
  'Thẻ ghi nợ',
  'Thẻ tín dụng',
  'Tài khoản ảo',
  'Đầu tư',
  'Nợ tôi / Khoản phải thu',
  'Tôi nợ / Khoản phải trả',
];

class AddAccountScreen extends StatefulWidget {
  final Account? account;
  const AddAccountScreen({super.key, this.account});

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  late final TextEditingController _name;
  late final TextEditingController _balance;
  late String _type, _code;
  late bool _include;
  late int _icon;
  bool _saving = false;

  CurrencyInfo get _currency => currencyInfo(_code);
  bool get _editing => widget.account != null;

  @override
  void initState() {
    super.initState();
    final a = widget.account;
    _name = TextEditingController(text: a?.name ?? '');
    _balance = TextEditingController(
      text: a == null ? '0' : formatEditableAmount(a.balance),
    );
    _type = a?.type ?? 'Mặc định';
    _code = a?.currencyCode ?? CurrencyService.primaryCurrency;
    _include = a?.includeInTotal ?? true;
    _icon = a?.iconCode ?? AccountIconCatalog.forType('Mặc định').codePoint;
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<void> _pickType() async {
    final value = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * .65,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Loại tài khoản',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: kAccountTypes.length,
                  itemBuilder: (context, index) {
                    final type = kAccountTypes[index];
                    return ListTile(
                      title: Text(type),
                      trailing: type == _type ? const Icon(Icons.check) : null,
                      onTap: () => Navigator.pop(sheetContext, type),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (value != null && mounted) {
      setState(() {
        _type = value;
        _icon = AccountIconCatalog.forType(value).codePoint;
      });
    }
  }

  Future<void> _pickCurrency() async {
    final value = await Navigator.pushNamed(
      context,
      AppRoutes.currencyPicker,
      arguments: CurrencyPickerArgs(selected: _code),
    );
    if (value is CurrencyInfo && mounted) {
      setState(() => _code = value.code);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _name.text.trim();
    final amount = parseEditableAmount(_balance.text) ?? 0;
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên tài khoản')),
      );
      return;
    }
    final old = widget.account;
    if (old != null &&
        old.currencyCode != _code &&
        AccountTransactionService.accountIsUsed(old.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể đổi tiền tệ khi tài khoản đã có giao dịch.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final account =
          old ??
          Account(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: name,
            type: _type,
            currencyCode: _code,
            currencyName: _currency.name,
            currencySymbol: _currency.symbol,
            balance: amount,
            iconCode: _icon,
          );
      account.name = name;
      account.type = _type;
      account.currencyCode = _code;
      account.currencyName = _currency.name;
      account.currencySymbol = _currency.symbol;
      account.balance = amount;
      account.iconCode = _icon;
      account.includeInTotal = _include;
      account.isLiability =
          _type == 'Thẻ tín dụng' || _type == 'Tôi nợ / Khoản phải trả';
      if (old != null) {
        await account.save();
      } else {
        await HiveService.getAccountBox().add(account);
      }
      if (mounted) Navigator.pop(context, account);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể lưu tài khoản. Hãy thử lại.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Sửa' : 'Thêm'),
        leadingWidth: 72,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        actions: [
          IconButton(
            tooltip: 'Lưu tài khoản',
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.check, size: 28),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionLabel('Tên tài khoản'),
          _InputBox(
            child: TextField(
              controller: _name,
              decoration: const InputDecoration(
                hintText: 'Vui lòng nhập tên tài khoản',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              style: textTheme.bodyLarge,
            ),
          ),
          const _SectionLabel('Loại'),
          _SelectTile(text: '', value: _type, onTap: _pickType),
          const _SectionLabel('Tiền tệ'),
          _SelectTile(
            text: '${_currency.code} (${_currency.symbol})',
            value: _currency.name,
            onTap: _pickCurrency,
          ),
          const _SectionLabel('Số tiền'),
          _InputBox(
            child: TextField(
              controller: _balance,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              style: textTheme.bodyLarge,
            ),
          ),
          const _SectionLabel('Biểu tượng'),
          _AccountIconPicker(
            selected: _icon,
            onChanged: (v) => setState(() => _icon = v),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: !_include,
                  onChanged: (v) => setState(() => _include = !v),
                ),
                const Text('Không tính vào tổng'),
              ],
            ),
          ),
          const _SectionLabel('Ghi chú'),
          const _InputBox(
            child: TextField(
              maxLines: 3,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8, left: 4),
    child: Row(
      children: [
        Container(width: 4, height: 24, color: context.appColors.brandYellow),
        const SizedBox(width: 10),
        Text(text, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}

class _InputBox extends StatelessWidget {
  final Widget child;
  const _InputBox({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(8),
    ),
    child: child,
  );
}

class _SelectTile extends StatelessWidget {
  final String text, value;
  final VoidCallback onTap;
  const _SelectTile({
    required this.text,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        color: theme.colorScheme.surface,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (text.isNotEmpty) Text(text, style: theme.textTheme.bodyLarge),
            if (text.isNotEmpty) const SizedBox(width: 16),
            Expanded(child: Text(value, style: theme.textTheme.bodyLarge)),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}

class _AccountIconPicker extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  const _AccountIconPicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final definition in AccountIconCatalog.all)
            Tooltip(
              message: definition.label,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onChanged(definition.icon.codePoint),
                child: SizedBox(
                  width: 64,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: selected == definition.icon.codePoint
                            ? colors.brandYellow
                            : scheme.surfaceContainer,
                        child: Icon(
                          definition.icon,
                          color: selected == definition.icon.codePoint
                              ? colors.onBrandYellow
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        definition.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
