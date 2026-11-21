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
import '../theme/app_colors.dart';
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
    final theme = Theme.of(context);
    final colors = context.appColors;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Chọn tháng', style: theme.textTheme.titleMedium),
              const Divider(),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 2,
                ),
                itemCount: 12,
                itemBuilder: (_, index) {
                  final month = index + 1;
                  final isSelected = month == _controller.selectedMonth;
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      _controller.setMonth(month);
                      Navigator.pop(sheetCtx);
                    },
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colors.brandYellow
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Thg $month',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isSelected
                              ? colors.onBrandYellow
                              : theme.colorScheme.onSurface,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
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
      appBar: AppBar(
        title: const Text('Sổ thu chi'),
        actions: [
          IconButton(
            tooltip: 'Tìm kiếm',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Chọn ngày',
            onPressed: () => _selectDate(context),
            icon: const Icon(Icons.calendar_month),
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
