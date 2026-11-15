import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/budget.dart';
import '../models/expense.dart';
import '../services/budget_service.dart';
import '../services/hive_service.dart';
import '../utils/category_style.dart';
import '../utils/ui_helpers.dart';
import '../widgets/budget_keypad_sheet.dart';
import '../widgets/budget_widgets.dart';
import '../widgets/month_picker_dialog.dart';
import 'budget_settings_screen.dart';


// Màn hình Ngân sách:thẻ ngân sách hàng tháng + thẻ từng danh mục đã đặt
class BudgetManageScreen extends StatefulWidget {
  final int? initialMonth;
  final int? initialYear;
  const BudgetManageScreen({super.key, this.initialMonth, this.initialYear});

  @override
  State<BudgetManageScreen> createState() => _BudgetManageScreenState();
}

// Quản lý trạng thái của màn hình BudgetManageScreen
class _BudgetManageScreenState extends State<BudgetManageScreen> {

  // Lưu tháng đang quản lý
  late int month = widget.initialMonth ?? DateTime.now().month;

   // Lưu năm đang quản lý; ưu tiên năm được truyền từ màn hình trước, nếu không có thì dùng năm hiện tại
  late int year = widget.initialYear ?? DateTime.now().year;

  // Mở hộp thoại chọn tháng và cập nhật tháng, năm sau khi người dùng xác nhận
  Future<void> _pickMonth() async {
    final r = await showMonthPickerDialog(context, month: month, year: year);
    
     // Nếu người dùng xác nhận lựa chọn và có kết quả thì cập nhật trạng thái màn hình
    if (r != null) setState(() { month = r.month; year = r.year; });
  }

  // Mở bàn phím nhập ngân sách cho một danh mục và lưu số tiền hợp lệ
  Future<void> _edit(String key, String title, double current) async {
    final v = await showBudgetKeypad(context, title: title, initial: current);

    // Mở bàn phím nhập ngân sách cho một danh mục và lưu số tiền hợp lệ
    if (v != null && v > 0) await BudgetService.setBudget(key, v, month, year);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T4.bg,
      appBar: AppBar(
        backgroundColor: T4.yellow,
        foregroundColor: T4.text,
        elevation: 0,
        centerTitle: true,
        title: const Text('Ngân sách', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          InkWell(
            onTap: _pickMonth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                Text('thg $month $year', style: const TextStyle(fontSize: 16)),
                const Icon(Icons.arrow_drop_down),
              ]),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: HiveService.getBox().listenable(),
        builder: (context, Box<Expense> expenseBox, _) {
          return ValueListenableBuilder(
            valueListenable: HiveService.getBudgetBox().listenable(),
            builder: (context, Box<Budget> budgetBox, _) {
              final budgets = budgetBox.values;
              final monthly = BudgetService.monthlyBudget(budgets, month, year);
              final cats = BudgetService.categoryBudgets(budgets, month, year);

              if (monthly == null && cats.isEmpty) {
                return Center(
                  child: Text('Chưa có ngân sách cho tháng này',
                      style: TextStyle(color: T4.sub, fontSize: 15)),
                );
              }

              final edit = Icon(Icons.edit_outlined, color: T4.sub, size: 22);
              return ListView(
                padding: const EdgeInsets.only(top: 1, bottom: 16),
                children: [
                  if (monthly != null)
                    BudgetInfoCard(
                      title: 'Ngân sách hàng tháng',
                      summary: BudgetService.summarizeMonthly(budgets, expenseBox.values, month, year),
                      trailing: edit,
                      onTap: () => _edit(BudgetService.monthlyKey, 'Ngân sách hàng tháng', monthly.amountLimit),
                    ),
                  for (final b in cats) ...[
                    const SizedBox(height: 10),
                    BudgetInfoCard(
                      title: b.category,
                      icon: CategoryStyle.iconOf(b.category),
                      iconColor: CategoryStyle.colorOf(b.category),
                      summary: BudgetService.summarizeCategory(
                          budgets, expenseBox.values, b.category, month, year),
                      trailing: edit,
                      onTap: () => _edit(b.category, b.category, b.amountLimit),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
      bottomNavigationBar: Container(
        color: T4.bg,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BudgetSettingsScreen(month: month, year: year)),
              ),
              icon: const Icon(Icons.add, size: 24),
              label: const Text('Cài đặt ngân sách', style: TextStyle(fontSize: 17)),
              style: ElevatedButton.styleFrom(
                backgroundColor: T4.yellow,
                foregroundColor: Colors.black87,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
