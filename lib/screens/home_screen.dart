import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app_routes.dart';
import '../controllers/home_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/expense.dart';
import '../services/account_transaction_service.dart';
import '../services/category_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../services/transaction_summary_service.dart';
import '../utils/error_logger.dart';
import '../widgets/common/confirm_dialog.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/home/daily_section_header.dart';
import '../widgets/home/month_summary_header.dart';
import '../widgets/home/transaction_tile.dart';
import '../widgets/month_picker_dialog.dart';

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

  Future<void> _pickMonthYear(BuildContext context) async {
    final picked = await showMonthPickerDialog(
      context,
      month: _controller.selectedMonth,
      year: _controller.selectedYear,
    );
    if (picked != null) {
      _controller.setMonthYear(picked.month, picked.year);
    }
  }

  Future<void> _performDeleteWithUndo(
    BuildContext context,
    Expense item,
  ) async {
    final backup = AccountTransactionService.snapshot(item);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await AccountTransactionService.delete(item);
      if (!context.mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Đã xóa giao dịch "${backup.category}"'),
          action: SnackBarAction(
            label: 'Hoàn tác',
            onPressed: () async {
              try {
                await AccountTransactionService.restore(backup);
              } catch (error, stackTrace) {
                ErrorLogger.log('HomeScreen.undoDelete', error, stackTrace);
              }
            },
          ),
        ),
      );
    } catch (error, stackTrace) {
      ErrorLogger.log('HomeScreen.deleteExpense', error, stackTrace);
      if (context.mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Không thể xóa giao dịch. Vui lòng thử lại.'),
          ),
        );
      }
    }
  }

  Future<void> _deleteExpense(BuildContext context, Expense item) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Xác nhận xóa',
      content: 'Bạn có muốn xóa giao dịch này?',
    );
    if (!confirmed || !context.mounted) return;
    await _performDeleteWithUndo(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.appTitle ?? 'Sổ thu chi'),
        actions: [
          IconButton(
            tooltip: l10n?.search ?? 'Tìm kiếm',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: l10n?.selectMonth ?? 'Chọn tháng',
            onPressed: () => _pickMonthYear(context),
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
          final groups = TransactionSummaryService.groupByDay(summary.items);

          return Column(
            children: [
              MonthSummaryHeader(
                selectedMonth: _controller.selectedMonth,
                selectedYear: _controller.selectedYear,
                summary: summary,
                onPickMonthYear: () => _pickMonthYear(context),
                onPreviousMonth: _controller.previousMonth,
                onNextMonth: _controller.nextMonth,
              ),
              Expanded(
                child: groups.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long_outlined,
                        message:
                            l10n?.emptyMonthMessage ??
                            'Chưa có chi tiêu nào trong tháng này',
                        actionLabel:
                            l10n?.addFirstTransaction ??
                            'Thêm giao dịch đầu tiên',
                        onAction: () =>
                            Navigator.pushNamed(context, AppRoutes.addExpense),
                      )
                    : CustomScrollView(
                        slivers: [
                          for (final group in groups) ...[
                            SliverToBoxAdapter(
                              child: DailySectionHeader(group: group),
                            ),
                            SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final item = group.items[index];
                                final scheme = Theme.of(context).colorScheme;
                                return Dismissible(
                                  key: ValueKey('tx_${item.key}'),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    color: scheme.error,
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.delete_outline,
                                          color: scheme.onError,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Xóa',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(color: scheme.onError),
                                        ),
                                      ],
                                    ),
                                  ),
                                  onDismissed: (_) {
                                    HapticFeedback.mediumImpact();
                                    _performDeleteWithUndo(context, item);
                                  },
                                  child: TransactionTile(
                                    item: item,
                                    onEdit: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.addExpense,
                                      arguments: AddExpenseArgs(expense: item),
                                    ),
                                    onDelete: () =>
                                        _deleteExpense(context, item),
                                  ),
                                );
                              }, childCount: group.items.length),
                            ),
                          ],
                          const SliverToBoxAdapter(child: SizedBox(height: 80)),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
