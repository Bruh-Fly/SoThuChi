import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../app_routes.dart';
import '../models/expense.dart';
import '../models/budget.dart';
import '../services/budget_service.dart';
import '../services/hive_service.dart';
import '../utils/ui_helpers.dart';
import '../widgets/budget_widgets.dart';
import '../widgets/month_picker_dialog.dart';
import 'account_screen.dart';

// Phân tích | Tài khoản · "Thống kê hàng tháng" · "Ngân sách hàng tháng"
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int currentTab = 0; // 0: Phân tích, 1: Tài khoản
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  Future<void> _pickMonth() async {
    final r = await showMonthPickerDialog(
      context,
      month: selectedMonth,
      year: selectedYear,
    );
    // Chỉ cập nhật dữ liệu nếu hộp thoại trả về kết quả khác null
    if (r != null) {
      setState(() {
        // Cập nhật tháng
        selectedMonth = r.month;

        //cap nhat nam
        selectedYear = r.year;
      });
    }
  }

  // Mở màn hình quản lý ngân sách và truyền tháng, năm đang được chọn
  void _openBudget() => Navigator.pushNamed(
    context,
    AppRoutes.budgetManage,
    arguments: BudgetManageArgs(
      initialMonth: selectedMonth,
      initialYear: selectedYear,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T4.bg,
      body: Column(
        children: [
          T4Header(
            labels: const ['Phân tích', 'Tài khoản'],
            index: currentTab,
            onChanged: (i) => setState(() => currentTab = i),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: HiveService.getBox().listenable(),
              builder: (context, Box<Expense> expenseBox, _) {
                return ValueListenableBuilder(
                  valueListenable: HiveService.getBudgetBox().listenable(),
                  builder: (context, Box<Budget> budgetBox, _) {
                    final expenses = expenseBox.values;
                    final income = BudgetService.totalIncome(
                      expenses,
                      selectedMonth,
                      selectedYear,
                    );
                    final expense = BudgetService.totalExpense(
                      expenses,
                      selectedMonth,
                      selectedYear,
                    );
                    final summary = BudgetService.summarizeMonthly(
                      budgetBox.values,
                      expenses,
                      selectedMonth,
                      selectedYear,
                    );

                    if (currentTab == 1) return const AccountScreen();
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _statsCard(expense, income),
                          const SizedBox(height: 18),
                          BudgetInfoCard(
                            title: 'Ngân sách hàng tháng',
                            summary: summary,
                            trailing: Icon(Icons.chevron_right, color: T4.sub),
                            onTap: _openBudget,
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  //  Card "Thống kê hàng tháng - Thg 10": Chi tiêu | Thu nhập | Số dư
  Widget _statsCard(double expense, double income) {
    final nowYear = DateTime.now().year;
    final title =
        'Thống kê hàng tháng - Thg $selectedMonth'
        '${selectedYear == nowYear ? '' : ' $selectedYear'}';

    Widget stat(String label, String value) => Expanded(
      child: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 16, color: T4.sub)),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(fontSize: 19, color: T4.text),
              ),
            ),
          ],
        ),
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: T4.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _pickMonth,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: T4.text.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: T4.sub),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  stat('Chi tiêu', fmtMoney(expense)),
                  stat('Thu nhập', fmtMoney(income)),
                  stat('Số dư', fmtMoney(income - expense)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
