import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/account.dart';
import '../data/accounts/account_icon_catalog.dart';
import '../services/hive_service.dart';
import '../services/account_transaction_service.dart';
import '../services/currency_service.dart';
import '../utils/currency_data.dart';
import '../utils/number_input_helper.dart';
import '../utils/ui_helpers.dart';

const _accountTypes = <String>[
  'Mặc định',
  'Tiền mặt',
  'Thẻ ghi nợ',
  'Thẻ tín dụng',
  'Tài khoản ảo',
  'Đầu tư',
  'Nợ tôi / Khoản phải thu',
  'Tôi nợ / Khoản phải trả',
];

IconData accountIcon(String type) {
  return AccountIconCatalog.forType(type);
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: CurrencyService.listenable,
    builder: (context, _, _) => ValueListenableBuilder<Box<Account>>(
      valueListenable: HiveService.getAccountBox().listenable(),
      builder: (context, box, _) {
        final primary = CurrencyService.primaryCurrency;
        final accounts = box.values.toList();
        var assets = 0.0;
        var debts = 0.0;
        var hasForeign = false;
        for (final a in accounts) {
          if (!a.includeInTotal) continue;
          if (CurrencyService.effectiveCode(a.currencyCode) != primary) {
            hasForeign = true;
          }
          final converted = CurrencyService.toPrimary(
            a.isLiability ? a.balance.abs() : a.balance,
            from: a.currencyCode,
          );
          if (a.isLiability) {
            debts = CurrencyService.add(debts, converted, primary);
          } else {
            assets = CurrencyService.add(assets, converted, primary);
          }
        }
        final grouped = <String, List<Account>>{};
        for (final a in accounts) {
          (grouped[a.type] ??= []).add(a);
        }
        return Column(
          children: [
            _AccountSummary(
              assets: assets,
              debts: debts,
              currencyCode: primary,
              hasForeignCurrency: hasForeign,
            ),
            Expanded(
              child: accounts.isEmpty
                  ? const Center(
                      child: Text(
                        'Chưa có tài khoản nào',
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 12),
                      children: [
                        for (final entry in grouped.entries)
                          _AccountGroup(
                            title: entry.key,
                            accounts: entry.value,
                            primaryCurrency: primary,
                          ),
                      ],
                    ),
            ),
            Container(
              color: T4.bg,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      label: 'Thêm tài khoản',
                      icon: Icons.add,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddAccountScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionButton(
                      label: 'Quản lý tài khoản',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ManageAccountsScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _AccountSummary extends StatelessWidget {
  final double assets, debts;
  final String currencyCode;
  final bool hasForeignCurrency;
  const _AccountSummary({
    required this.assets,
    required this.debts,
    required this.currencyCode,
    required this.hasForeignCurrency,
  });
  String money(double v) =>
      CurrencyService.format(v, currencyCode: currencyCode);
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tài sản ròng ($currencyCode)',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 18),
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            money(CurrencyService.subtract(assets, debts, currencyCode)),
            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
          ),
        ),
        if (hasForeignCurrency) ...[
          const SizedBox(height: 6),
          Text(
            'Quy đổi tham khảo sang $currencyCode theo tỷ giá trong Cài đặt.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(label: 'Tài sản', value: money(assets)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _SummaryCard(label: 'Nợ phải trả', value: money(debts)),
            ),
          ],
        ),
      ],
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  final String label, value;
  const _SummaryCard({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 12, 18),
    decoration: BoxDecoration(
      color: const Color(0xfffafafa),
      border: Border.all(color: Colors.black12),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 28,
              decoration: BoxDecoration(
                color: T4.yellow,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(value, style: const TextStyle(fontSize: 27)),
      ],
    ),
  );
}

class _AccountGroup extends StatelessWidget {
  final String title;
  final List<Account> accounts;
  final String primaryCurrency;
  const _AccountGroup({
    required this.title,
    required this.accounts,
    required this.primaryCurrency,
  });
  @override
  Widget build(BuildContext context) {
    final groupTotal = accounts.fold(
      0.0,
      (s, a) => CurrencyService.add(
        s,
        CurrencyService.toPrimary(a.balance, from: a.currencyCode),
        primaryCurrency,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              Text(
                CurrencyService.format(
                  groupTotal,
                  currencyCode: primaryCurrency,
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        Container(
          color: Colors.white,
          child: Column(
            children: [
              for (final a in accounts)
                ListTile(
                  leading: _AccountIcon(account: a),
                  title: Text(a.name, style: const TextStyle(fontSize: 17)),
                  subtitle: Text(
                    '${a.currencyCode} · ${a.currencyName}',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        CurrencyService.format(
                          a.balance,
                          currencyCode: a.currencyCode,
                        ),
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.black38),
                    ],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddAccountScreen(account: a),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountIcon extends StatelessWidget {
  final Account account;
  const _AccountIcon({required this.account});
  @override
  Widget build(BuildContext context) => Container(
    width: 58,
    height: 58,
    decoration: BoxDecoration(
      color: T4.yellow,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Icon(AccountIconCatalog.iconByCodePoint(account.iconCode), size: 31),
  );
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  const _ActionButton({required this.label, this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => ElevatedButton.icon(
    onPressed: onTap,
    icon: icon == null
        ? const SizedBox.shrink()
        : Icon(icon, color: Colors.black),
    label: Text(
      label,
      style: const TextStyle(color: Colors.black, fontSize: 15),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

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
    _icon = a?.iconCode ?? accountIcon('Mặc định').codePoint;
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
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Loại tài khoản',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _accountTypes.length,
                  itemBuilder: (context, index) {
                    final type = _accountTypes[index];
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
        _icon = accountIcon(value).codePoint;
      });
    }
  }

  Future<void> _pickCurrency() async {
    final value = await Navigator.push<CurrencyInfo>(
      context,
      MaterialPageRoute(builder: (_) => CurrencyPickerScreen(selected: _code)),
    );
    if (value != null) setState(() => _code = value.code);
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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: T4.bg,
    appBar: AppBar(
      backgroundColor: T4.yellow,
      title: Text(
        _editing ? 'Sửa' : 'Thêm',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      leading: TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text(
          'Hủy',
          style: TextStyle(color: Colors.black, fontSize: 16),
        ),
      ),
      actions: [
        IconButton(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.check, color: Colors.black, size: 30),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionLabel('Tên tài khoản'),
        _Input(
          controller: null,
          child: TextField(
            controller: _name,
            decoration: const InputDecoration(
              hintText: 'Vui lòng nhập tên tài khoản',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            style: TextStyle(fontSize: 18),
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
        _Input(
          controller: _balance,
          child: TextField(
            controller: _balance,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            style: const TextStyle(fontSize: 18),
          ),
        ),
        const _SectionLabel('Biểu tượng'),
        _IconPicker(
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
                activeTrackColor: T4.yellow,
              ),
              const Text('Không tính vào tổng'),
            ],
          ),
        ),
        const _SectionLabel('Ghi chú'),
        _Input(
          controller: null,
          child: const TextField(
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

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8, left: 4),
    child: Row(
      children: [
        Container(width: 4, height: 27, color: T4.yellow),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 17)),
      ],
    ),
  );
}

class _Input extends StatelessWidget {
  final TextEditingController? controller;
  final Widget child;
  const _Input({required this.controller, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(6),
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
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      color: Colors.white,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          if (text.isNotEmpty) Text(text, style: const TextStyle(fontSize: 18)),
          if (text.isNotEmpty) const SizedBox(width: 18),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 18))),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
    ),
  );
}

class _IconPicker extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  const _IconPicker({required this.selected, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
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
                            ? T4.yellow
                            : Colors.grey.shade100,
                        child: Icon(definition.icon, color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        definition.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10),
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

class CurrencyPickerScreen extends StatelessWidget {
  final String selected;
  const CurrencyPickerScreen({super.key, required this.selected});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: T4.bg,
    appBar: AppBar(
      backgroundColor: T4.yellow,
      title: const Text(
        'Tiền tệ',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      actions: [
        IconButton(
          tooltip: 'Tìm kiếm tiền tệ',
          onPressed: () => showSearch(
            context: context,
            delegate: _CurrencySearchDelegate(selected),
          ),
          icon: const Icon(Icons.search),
        ),
      ],
    ),
    body: Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tiền tệ mặc định', style: TextStyle(fontSize: 18)),
              Text(
                '$selected (${currencyInfo(selected).name})',
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: allCurrencies.length,
            itemBuilder: (_, i) {
              final c = allCurrencies[i];
              final isSelected = c.code == selected;
              return ListTile(
                tileColor: Colors.white,
                title: Text(
                  '${c.code} (${c.symbol})',
                  style: const TextStyle(fontSize: 17),
                ),
                subtitle: Text(c.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (c.code != 'USD')
                      Text(
                        '${c.code} 1 = USD ${c.usdRate.toStringAsFixed(4)}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                    const SizedBox(width: 12),
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: isSelected
                          ? T4.yellow
                          : Colors.transparent,
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.black)
                          : null,
                    ),
                  ],
                ),
                onTap: () => Navigator.pop(context, c),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _CurrencySearchDelegate extends SearchDelegate<CurrencyInfo?> {
  final String selected;
  _CurrencySearchDelegate(this.selected);
  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear)),
  ];
  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_back),
  );
  @override
  Widget buildResults(BuildContext context) => _results(context);
  @override
  Widget buildSuggestions(BuildContext context) => _results(context);
  Widget _results(BuildContext context) {
    final list = allCurrencies
        .where(
          (c) =>
              '${c.code} ${c.name}'.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    return ListView(
      children: [
        for (final c in list)
          ListTile(
            title: Text('${c.code} (${c.symbol})'),
            subtitle: Text(c.name),
            trailing: c.code == selected ? const Icon(Icons.check) : null,
            onTap: () => close(context, c),
          ),
      ],
    );
  }
}

class ManageAccountsScreen extends StatefulWidget {
  const ManageAccountsScreen({super.key});
  @override
  State<ManageAccountsScreen> createState() => _ManageAccountsScreenState();
}

class _ManageAccountsScreenState extends State<ManageAccountsScreen> {
  Future<void> _delete(BuildContext context, Account a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa tài khoản?'),
        content: Text('Xóa "${a.name}" khỏi danh sách tài khoản?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    if (AccountTransactionService.accountIsUsed(a.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Không thể xóa tài khoản đang được dùng trong giao dịch.',
          ),
        ),
      );
      return;
    }
    await a.delete();
  }

  Future<void> _reorder(List<Account> items, int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    final moved = items.removeAt(oldIndex);
    items.insert(newIndex, moved);
    final box = HiveService.getAccountBox();
    for (var i = 0; i < items.length; i++) {
      await box.putAt(i, items[i]);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T4.bg,
      appBar: AppBar(
        backgroundColor: T4.yellow,
        title: const Text(
          'Quản lý tài khoản',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const AlertDialog(
                title: Text('Quản lý tài khoản'),
                content: Text(
                  'Dùng biểu tượng ghim để chọn tài khoản mặc định. Bạn có thể sửa, xóa hoặc kéo thả từng tài khoản.',
                ),
              ),
            ),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<Account>>(
        valueListenable: HiveService.getAccountBox().listenable(),
        builder: (context, box, _) {
          final items = box.values.toList();
          return Column(
            children: [
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('Chưa có tài khoản nào'))
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.only(top: 8),
                        itemCount: items.length,
                        onReorder: (oldIndex, newIndex) =>
                            _reorder(items, oldIndex, newIndex),
                        itemBuilder: (context, i) {
                          final account = items[i];
                          return ListTile(
                            key: ValueKey(account.key),
                            tileColor: Colors.white,
                            leading: _AccountIcon(account: account),
                            title: Text(account.name),
                            subtitle: Text(
                              '${account.type} · ${account.currencyCode} ${fmtMoney(account.balance)}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => _delete(context, account),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.grey,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AddAccountScreen(account: account),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.grey,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    for (final item in items) {
                                      item.pinned = identical(item, account);
                                      await item.save();
                                    }
                                  },
                                  icon: Icon(
                                    account.pinned
                                        ? Icons.push_pin
                                        : Icons.push_pin_outlined,
                                    color: account.pinned
                                        ? Colors.black
                                        : Colors.grey,
                                  ),
                                ),
                                const Icon(
                                  Icons.drag_handle,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddAccountScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Thêm'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: T4.yellow,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
