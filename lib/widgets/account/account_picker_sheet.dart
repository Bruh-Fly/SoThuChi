import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../app_routes.dart';
import '../../data/accounts/account_icon_catalog.dart';
import '../../models/account.dart';
import '../../services/hive_service.dart';
import '../../theme/app_colors.dart';
import '../common/amount_text.dart';

Future<Account?> showAccountPickerSheet(
  BuildContext context, {
  String? selectedAccountId,
  String? excludeAccountId,
}) => showModalBottomSheet<Account>(
  context: context,
  isScrollControlled: true,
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
    final account = await Navigator.pushNamed(context, AppRoutes.addAccount);
    if (account is Account && mounted) Navigator.pop(context, account);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final maxHeight = MediaQuery.sizeOf(context).height * .78;

    return SafeArea(
      child: SizedBox(
        height: maxHeight,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                  Expanded(
                    child: Text(
                      'Tài khoản',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Thêm tài khoản',
                    onPressed: _addAccount,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ValueListenableBuilder<Box<Account>>(
                valueListenable: HiveService.getAccountBox().listenable(),
                builder: (context, box, _) {
                  final all = box.values.toList();
                  final items = all
                      .where((account) => account.id != widget.excludeAccountId)
                      .toList();
                  if (items.isEmpty) {
                    return _emptyState(context, hasAccounts: all.isNotEmpty);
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
                          backgroundColor: colors.brandYellow.withValues(
                            alpha: 0.35,
                          ),
                          child: Icon(
                            AccountIconCatalog.iconByCodePoint(
                              account.iconCode,
                            ),
                            color: scheme.onSurface,
                          ),
                        ),
                        title: Text(account.name),
                        subtitle: Text(
                          '${account.currencyCode} · ${account.currencyName}',
                        ),
                        trailing: selected
                            ? Icon(Icons.check_circle, color: colors.income)
                            : AmountText(
                                amount: account.balance,
                                currencyCode: account.currencyCode,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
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

  Widget _emptyState(BuildContext context, {required bool hasAccounts}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined, size: 72, color: scheme.outline),
            const SizedBox(height: 14),
            Text(
              hasAccounts ? 'Không có tài khoản khác' : 'Chưa có dữ liệu',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (!hasAccounts) ...[
              const SizedBox(height: 16),
              Text(
                'Tạo tài khoản để theo dõi số dư và giao dịch của bạn.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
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
}
