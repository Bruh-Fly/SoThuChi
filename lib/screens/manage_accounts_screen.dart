import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app_routes.dart';
import '../data/accounts/account_icon_catalog.dart';
import '../models/account.dart';
import '../services/account_transaction_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../utils/ui_helpers.dart';
import '../widgets/common/confirm_dialog.dart';
import '../widgets/common/empty_state.dart';

class ManageAccountsScreen extends StatefulWidget {
  const ManageAccountsScreen({super.key});

  @override
  State<ManageAccountsScreen> createState() => _ManageAccountsScreenState();
}

class _ManageAccountsScreenState extends State<ManageAccountsScreen> {
  Future<void> _delete(BuildContext context, Account a) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Xóa tài khoản?',
      content: 'Xóa "${a.name}" khỏi danh sách tài khoản?',
    );
    if (!ok || !context.mounted) return;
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
            tooltip: 'Hướng dẫn',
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
                    ? const EmptyState(message: 'Chưa có tài khoản nào')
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
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: T4.yellow,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                AccountIconCatalog.iconByCodePoint(
                                  account.iconCode,
                                ),
                                size: 26,
                              ),
                            ),
                            title: Text(account.name),
                            subtitle: Text(
                              '${account.type} · ${CurrencyService.format(account.balance, currencyCode: account.currencyCode)}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Xóa tài khoản',
                                  onPressed: () => _delete(context, account),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.grey,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Sửa tài khoản',
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.addAccount,
                                    arguments: AddAccountArgs(account: account),
                                  ),
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.grey,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Ghim mặc định',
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
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.addAccount),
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
