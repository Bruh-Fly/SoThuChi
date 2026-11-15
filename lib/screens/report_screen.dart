import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../models/budget.dart';
import '../services/budget_service.dart';
import '../services/hive_service.dart';
import '../utils/category_style.dart';
import '../utils/ui_helpers.dart';
import '../widgets/budget_widgets.dart';
import '../widgets/month_picker_dialog.dart';
import 'budget_manage_screen.dart';
import 'home_screen.dart';
import 'add_expense_screen.dart';
import 'chart_screen.dart';
import 'profile_screen.dart';

// Phân tích | Tài khoản · "Thống kê hàng tháng" · "Ngân sách hàng tháng"
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const Color _yellow = CategoryStyle.primaryYellow;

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
  void _openBudget() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BudgetManageScreen(
        initialMonth: selectedMonth,
        initialYear: selectedYear,
      ),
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

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _statsCard(expense, income),
                          const SizedBox(height: 18),
                          if (currentTab == 0)
                            BudgetInfoCard(
                              title: 'Ngân sách hàng tháng',
                              summary: summary,
                              trailing: Icon(
                                Icons.chevron_right,
                                color: T4.sub,
                              ),
                              onTap: _openBudget,
                            )
                          else
                            _accountPlaceholder(),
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

      bottomNavigationBar: _buildBottomBar(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, _, __) => const AddExpenseScreen(),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        ),
        backgroundColor: _yellow,
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add, size: 32, color: Colors.black87),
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

  // Tab Tài khoản
  Widget _accountPlaceholder() {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 72, color: T4.line),
          const SizedBox(height: 12),
          Text(
            'Tính năng Quản lý Tài khoản\nđang được phát triển bởi TV3',
            textAlign: TextAlign.center,
            style: TextStyle(color: T4.sub, fontSize: 15),
          ),
        ],
      ),
    );
  }

  // Bottom nav
  Widget _buildBottomBar() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 5,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.description, 'Trang chủ', false, () {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, _, __) => const HomeScreen(),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                ),
              );
            }),
            _navItem(Icons.pie_chart_outline, 'Biểu đồ', false, () {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, _, __) => const ChartScreen(),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                ),
              );
            }),
            const SizedBox(width: 40),
            _navItem(Icons.assignment, 'Báo cáo', true, () {}),
            _navItem(Icons.person_outline, 'Tôi', false, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: active ? _yellow : Colors.grey, size: 24),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? _yellow : Colors.grey,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
