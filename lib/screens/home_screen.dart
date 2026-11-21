import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app_routes.dart';
import '../controllers/home_controller.dart';
import '../models/expense.dart';
import '../services/account_transaction_service.dart';
import '../services/category_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../services/transaction_summary_service.dart';
import '../utils/error_logger.dart';
import '../widgets/common/confirm_dialog.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/home/month_summary_header.dart';
import '../widgets/home/transaction_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller = HomeController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_controller.selectedYear, _controller.selectedMonth),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFFFD740),
            onPrimary: Colors.black,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _controller.setMonthYear(picked.month, picked.year);
    }
  }

  void _showYearPicker(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chọn năm'),
        content: SizedBox(
          width: 300,
          height: 300,
          child: YearPicker(
            firstDate: DateTime(2000),
            lastDate: DateTime(2101),
            selectedDate: DateTime(_controller.selectedYear, 1, 1),
            onChanged: (datetime) {
              _controller.setYear(datetime.year);
              Navigator.pop(ctx);
            },
          ),
        ),
      ),
    );
  }

  void _showMonthPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Container(
        padding: const EdgeInsets.all(16),
        height: 250,
        child: Column(
          children: [
            const Text(
              'Chọn tháng',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 2,
                ),
                itemCount: 12,
                itemBuilder: (_, index) {
                  final month = index + 1;
                  final isSelected = month == _controller.selectedMonth;
                  return InkWell(
                    onTap: () {
                      _controller.setMonth(month);
                      Navigator.pop(sheetCtx);
                    },
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFFD740)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Thg $month',
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteExpense(BuildContext context, Expense item) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Xác nhận xóa',
      content: 'Bạn có muốn xóa giao dịch này?',
    );
    if (!confirmed) return;
    try {
      await AccountTransactionService.delete(item);
    } catch (error, stackTrace) {
      ErrorLogger.log('HomeScreen.deleteExpense', error, stackTrace);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể xóa giao dịch. Vui lòng thử lại.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD740),
        elevation: 0,
        title: const Text(
          'Sổ thu chi',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Tìm kiếm',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
            icon: const Icon(Icons.search, color: Colors.black),
          ),
          IconButton(
            tooltip: 'Chọn ngày',
            onPressed: () => _selectDate(context),
            icon: const Icon(Icons.calendar_month, color: Colors.black),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          _controller,
          CurrencyService.listenable,
          CategoryService.listenable,
          HiveService.getBox().listenable(),
        ]),
        builder: (context, _) {
          final summary = TransactionSummaryService.summarizeMonth(
            HiveService.getBox().values,
            _controller.selectedMonth,
            _controller.selectedYear,
          );
          final expenses = summary.items;

          return Column(
            children: [
              MonthSummaryHeader(
                selectedMonth: _controller.selectedMonth,
                selectedYear: _controller.selectedYear,
                summary: summary,
                onPickMonth: () => _showMonthPicker(context),
                onPickYear: () => _showYearPicker(context),
              ),
              Expanded(
                child: expenses.isEmpty
                    ? const EmptyState(
                        message: 'Chưa có chi tiêu nào trong tháng này',
                      )
                    : ListView.builder(
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final item = expenses[index];
                          return TransactionTile(
                            item: item,
                            onEdit: () => Navigator.pushNamed(
                              context,
                              AppRoutes.addExpense,
                              arguments: AddExpenseArgs(expense: item),
                            ),
                            onDelete: () => _deleteExpense(context, item),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
