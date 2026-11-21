import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/budget.dart';
import '../services/budget_service.dart';
import '../services/hive_service.dart';
import '../utils/category_style.dart';
import '../widgets/budget_keypad_sheet.dart';
import '../widgets/common/amount_text.dart';
import '../widgets/common/confirm_dialog.dart';

class BudgetSettingsScreen extends StatelessWidget {
  final int month;
  final int year;

  const BudgetSettingsScreen({
    super.key,
    required this.month,
    required this.year,
  });

  Future<void> _edit(
    BuildContext context,
    String key,
    String title,
    double current,
  ) async {
    final v = await showBudgetKeypad(context, title: title, initial: current);
    if (v != null && v > 0) await BudgetService.setBudget(key, v, month, year);
  }

  Future<void> _delete(BuildContext context, String key, String title) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Xóa ngân sách',
      content: 'Xóa ngân sách "$title" của tháng $month/$year?',
    );
    if (ok) await BudgetService.removeBudget(key, month, year);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget row({
      required String key,
      required String title,
      required Budget? b,
      Widget? leading,
    }) {
      return Column(
        children: [
          ListTile(
            tileColor: scheme.surface,
            onTap: () => _edit(context, key, title, b?.amountLimit ?? 0),
            contentPadding: const EdgeInsets.only(left: 4, right: 12),
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Xóa ngân sách',
                  icon: Icon(
                    Icons.delete_outline,
                    color: b != null ? scheme.error : scheme.outlineVariant,
                  ),
                  onPressed: b != null
                      ? () => _delete(context, key, title)
                      : null,
                ),
                ?leading,
              ],
            ),
            title: Text(title, style: theme.textTheme.titleMedium),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (b != null)
                  AmountText(
                    amount: b.amountLimit,
                    style: theme.textTheme.bodyLarge,
                  )
                else
                  Text(
                    'Sửa',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Cài đặt ngân sách'),
      ),
      body: ValueListenableBuilder(
        valueListenable: HiveService.getBudgetBox().listenable(),
        builder: (context, Box<Budget> box, _) {
          final all = box.values;
          return ListView(
            children: [
              row(
                key: BudgetService.monthlyKey,
                title: 'Ngân sách hàng tháng',
                b: BudgetService.monthlyBudget(all, month, year),
              ),
              for (final c in CategoryStyle.expenseCategories)
                row(
                  key: c,
                  title: c,
                  b: BudgetService.findBudget(all, c, month, year),
                  leading: CircleAvatar(
                    radius: 22,
                    backgroundColor: CategoryStyle.colorOf(c),
                    child: Icon(
                      CategoryStyle.iconOf(c),
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
