import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:money_checker/app_routes.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/services/excel_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/services/transaction_search_service.dart';
import 'package:money_checker/theme/app_colors.dart';
import 'package:money_checker/utils/error_logger.dart';
import 'package:money_checker/widgets/common/amount_text.dart';
import 'package:money_checker/widgets/common/empty_state.dart';
import 'package:money_checker/widgets/search/search_filter_sheet.dart';

final DateFormat _searchDateFmt = DateFormat('dd/MM/yyyy');

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  SearchFilterCriteria _criteria = const SearchFilterCriteria();
  bool _exporting = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  SearchFilterCriteria get _activeCriteria => SearchFilterCriteria(
    query: _query.text,
    range: _criteria.range,
    category: _criteria.category,
    account: _criteria.account,
    isIncome: _criteria.isIncome,
    minAmount: _criteria.minAmount,
    maxAmount: _criteria.maxAmount,
  );

  Future<void> _openFilters(List<Expense> all) async {
    final updated = await showSearchFilterSheet(
      context,
      allExpenses: all,
      initial: _activeCriteria,
    );
    if (updated != null && mounted) {
      setState(() => _criteria = updated);
    }
  }

  Future<void> _exportExcel() async {
    setState(() => _exporting = true);
    try {
      final results = TransactionSearchService.filter(
        HiveService.getBox().values,
        _activeCriteria,
      );
      await ExcelService.exportAndShare(results);
    } catch (e, stackTrace) {
      ErrorLogger.log('SearchScreen.exportExcel', e, stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể xuất tệp Excel. Vui lòng thử lại.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm'),
        actions: [
          IconButton(
            tooltip: 'Xuất Excel',
            onPressed: _exporting ? null : _exportExcel,
            icon: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share),
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<Expense>>(
        valueListenable: HiveService.getBox().listenable(),
        builder: (context, box, _) {
          final all = box.values.toList();
          final results = TransactionSearchService.filter(all, _activeCriteria);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _query,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Tên giao dịch, ghi chú, danh mục',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Bộ lọc',
                      style: IconButton.styleFrom(
                        backgroundColor: _criteria.hasActiveFilters
                            ? colors.brandYellow
                            : scheme.surface,
                        foregroundColor: _criteria.hasActiveFilters
                            ? colors.onBrandYellow
                            : scheme.onSurface,
                      ),
                      onPressed: () => _openFilters(all),
                      icon: const Icon(Icons.tune),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: results.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        message: 'Không tìm thấy giao dịch phù hợp',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) =>
                            _SearchResultTile(expense: results[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final Expense expense;
  const _SearchResultTile({required this.expense});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isTransfer = expense.isTransfer;
    final accentColor = isTransfer
        ? colors.transfer
        : expense.isIncome
        ? colors.income
        : colors.expense;

    return ListTile(
      tileColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: CircleAvatar(
        backgroundColor: accentColor.withValues(alpha: 0.16),
        child: Icon(
          isTransfer
              ? Icons.swap_horiz
              : expense.isIncome
              ? Icons.south_west
              : Icons.north_east,
          color: accentColor,
        ),
      ),
      title: Text(
        isTransfer
            ? '${expense.accountName} → ${expense.transferToAccountName}'
            : expense.title,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Text(
        '${isTransfer ? 'Chuyển khoản · Nhận ${CurrencyService.format(expense.transferToAmount, currencyCode: expense.transferToCurrencyCode)}' : expense.category}'
        ' · ${_searchDateFmt.format(expense.date)}'
        '${expense.note.isEmpty ? '' : '\n${expense.note}'}',
        style: theme.textTheme.bodySmall,
      ),
      isThreeLine: expense.note.isNotEmpty,
      trailing: AmountText(
        amount: expense.amount,
        currencyCode: expense.accountCurrencyCode,
        prefix: isTransfer ? '' : (expense.isIncome ? '+' : '-'),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: accentColor,
        ),
      ),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.addExpense,
        arguments: AddExpenseArgs(expense: expense),
      ),
    );
  }
}
