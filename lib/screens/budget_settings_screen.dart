import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/budget.dart';
import '../services/budget_service.dart';
import '../services/hive_service.dart';
import '../utils/category_style.dart';
import '../utils/ui_helpers.dart';
import '../widgets/budget_keypad_sheet.dart';

// Màn hình Cài đặt ngân sách danh sách ngân sách hàng tháng + từng danh mục.
///Chạm một dòng để nhập số tiền; biểu tượng thùng rác để xóa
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa ngân sách'),
        content: Text('Xóa ngân sách "$title" của tháng $month/$year?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: T4.red)),
          ),
        ],
      ),
    );
    if (ok == true) await BudgetService.removeBudget(key, month, year);
  }

  @override
  Widget build(BuildContext context) {
    Widget row({
      required String key,
      required String title,
      required Budget? b,
      Widget? leading,
    }) {
      return Column(
        children: [
          ListTile(
            onTap: () => _edit(context, key, title, b?.amountLimit ?? 0),
            contentPadding: const EdgeInsets.only(left: 4, right: 12),
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: b != null ? T4.red : T4.line,
                  ),
                  onPressed: b != null
                      ? () => _delete(context, key, title)
                      : null,
                ),
                ?leading,
              ],
            ),
            title: Text(title, style: TextStyle(fontSize: 18, color: T4.text)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  b != null ? fmtMoney(b.amountLimit) : 'Sửa',
                  style: TextStyle(
                    fontSize: 16,
                    color: b != null ? T4.text : T4.sub,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: T4.sub),
              ],
            ),
          ),
          Divider(height: 1, color: T4.line),
        ],
      );
    }

    return Scaffold(
      backgroundColor: T4.bg,
      appBar: AppBar(
        backgroundColor: T4.yellow,
        foregroundColor: T4.text,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Cài đặt ngân sách',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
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
                    radius: 27,
                    backgroundColor: CategoryStyle.colorOf(c),
                    child: Icon(
                      CategoryStyle.iconOf(c),
                      color: Colors.white,
                      size: 26,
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
