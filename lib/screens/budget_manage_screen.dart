import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app_routes.dart';
import '../services/budget_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../utils/category_style.dart';
import '../widgets/budget_keypad_sheet.dart';
import '../widgets/budget_widgets.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/month_picker_dialog.dart';

class BudgetManageScreen extends StatefulWidget {
  final int? initialMonth;
  final int? initialYear;
  const BudgetManageScreen({super.key, this.initialMonth, this.initialYear});

  @override
  State<BudgetManageScreen> createState() => _BudgetManageScreenState();
}

class _BudgetManageScreenState extends State<BudgetManageScreen> {
  late int month = widget.initialMonth ?? DateTime.now().month;
  late int year = widget.initialYear ?? DateTime.now().year;

  Future<void> _pickMonth() async {
    final r = await showMonthPickerDialog(context, month: month, year: year);
    if (r != null) {
      setState(() {
        month = r.month;
        year = r.year;
      });
    }
  }

  Future<void> _edit(String key, String title, double current) async {
    final v = await showBudgetKeypad(context, title: title, initial: current);
    if (v != null && v > 0) await BudgetService.setBudget(key, v, month, year);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Ngân sách'),
        actions: [
          InkWell(
            onTap: _pickMonth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Text('thg $month $year'),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          CurrencyService.listenable,
          HiveService.getBox().listenable(),
          HiveService.getBudgetBox().listenable(),
        ]),
        builder: (context, _) {
          final budgets = HiveService.getBudgetBox().values;
          final expenses = HiveService.getBox().values;
          final monthly = BudgetService.monthlyBudget(budgets, month, year);
          final cats = BudgetService.categoryBudgets(budgets, month, year);

          if (monthly == null && cats.isEmpty) {
            return const EmptyState(
              message: 'Chưa có ngân sách cho tháng này',
            );
          }

          final edit = Icon(
            Icons.edit_outlined,
            color: scheme.onSurfaceVariant,
            size: 22,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              if (monthly != null)
                BudgetInfoCard(
                  title: 'Ngân sách hàng tháng',
                  summary: BudgetService.summarizeMonthly(
                    budgets,
                    expenses,
                    month,
                    year,
                  ),
                  trailing: edit,
                  onTap: () => _edit(
                    BudgetService.monthlyKey,
                    'Ngân sách hàng tháng',
                    monthly.amountLimit,
                  ),
                ),
              for (final b in cats) ...[
                const SizedBox(height: 10),
                BudgetInfoCard(
                  title: b.category,
                  icon: CategoryStyle.iconOf(b.category),
                  iconColor: CategoryStyle.colorOf(b.category),
                  summary: BudgetService.summarizeCategory(
                    budgets,
                    expenses,
                    b.category,
                    month,
                    year,
                  ),
                  trailing: edit,
                  onTap: () => _edit(b.category, b.category, b.amountLimit),
                ),
              ],
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: FilledButton.icon(
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.budgetSettings,
              arguments: BudgetSettingsArgs(month: month, year: year),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Cài đặt ngân sách'),
          ),
        ),
      ),
    );
  }
}
