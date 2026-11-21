import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/account.dart';
import '../../screens/account_screen.dart';
import '../../services/hive_service.dart';
import '../../utils/ui_helpers.dart';
import '../../data/accounts/account_icon_catalog.dart';

Future<Account?> showAccountPickerSheet(
  BuildContext context, {
  String? selectedAccountId,
  String? excludeAccountId,
}) => showModalBottomSheet<Account>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (_) => AccountPickerSheet(
    selectedAccountId: selectedAccountId,
    excludeAccountId: excludeAccountId,
  ),
);

class AccountPickerSheet extends StatefulWidget {
  final String? selectedAccountId;
  final String? excludeAccountId;

  const AccountPickerSheet({
    super.key,
    this.selectedAccountId,
    this.excludeAccountId,
  });

  @override
  State<AccountPickerSheet> createState() => _AccountPickerSheetState();
}

class _AccountPickerSheetState extends State<AccountPickerSheet> {
  Future<void> _addAccount() async {
    final account = await Navigator.push<Account>(
      context,
      MaterialPageRoute(builder: (_) => const AddAccountScreen()),
    );
    if (account != null && mounted) Navigator.pop(context, account);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * .78;
    return SafeArea(
      child: SizedBox(
        height: maxHeight,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 27),
                  ),
                  const Expanded(
                    child: Text(
                      'Tài khoản',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Thêm tài khoản',
                    onPressed: _addAccount,
                    icon: const Icon(Icons.add, size: 30),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ValueListenableBuilder<Box<Account>>(
                valueListenable: HiveService.getAccountBox().listenable(),
                builder: (context, box, _) {
                  final all = box.values.toList();
                  final items = all
                      .where((account) => account.id != widget.excludeAccountId)
                      .toList();
                  if (items.isEmpty) {
                    return _emptyState(hasAccounts: all.isNotEmpty);
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final account = items[index];
                      final selected = account.id == widget.selectedAccountId;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: T4.yellow.withValues(alpha: .35),
                          child: Icon(
                            AccountIconCatalog.iconByCodePoint(
                              account.iconCode,
                            ),
                            color: Colors.black87,
                          ),
                        ),
                        title: Text(account.name),
                        subtitle: Text(
                          '${account.currencyCode} · ${account.currencyName}',
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle,
                                color: Color(0xffffd740),
                              )
                            : Text(
                                '${account.currencyCode} ${fmtMoney(account.balance)}',
                                style: const TextStyle(color: Colors.black54),
                              ),
                        onTap: () => Navigator.pop(context, account),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState({required bool hasAccounts}) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 72,
            color: Colors.grey.shade500,
          ),
          const SizedBox(height: 14),
          Text(
            hasAccounts ? 'Không có tài khoản khác' : 'Chưa có dữ liệu',
            style: TextStyle(fontSize: 19, color: Colors.grey.shade600),
          ),
          if (!hasAccounts) ...[
            const SizedBox(height: 24),
            Text(
              'Tạo tài khoản để theo dõi số dư và giao dịch của bạn.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _addAccount,
              icon: const Icon(Icons.add),
              label: const Text('Thêm tài khoản'),
            ),
          ],
        ],
      ),
    ),
  );
}
