import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/services/excel_service.dart';
import 'package:money_checker/services/hive_service.dart';
import 'package:money_checker/utils/currency_data.dart';
import 'package:money_checker/utils/error_logger.dart';
import 'package:money_checker/screens/add_expense_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  DateTimeRange? _range;
  String? _category;
  String? _account;
  bool? _isIncome;
  double? _minAmount;
  double? _maxAmount;
  bool _exporting = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _showFilters(List<Expense> all) async {
    final categories =
        all.map((e) => e.category).where((e) => e.isNotEmpty).toSet().toList()
          ..sort();
    final accounts =
        all
            .map((e) => e.accountName)
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final minController = TextEditingController(
      text: _minAmount?.toStringAsFixed(0) ?? '',
    );
    final maxController = TextEditingController(
      text: _maxAmount?.toStringAsFixed(0) ?? '',
    );
    var range = _range;
    var category = _category;
    var account = _account;
    var income = _isIncome;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Bộ lọc giao dịch',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.date_range),
                    title: Text(
                      range == null
                          ? 'Chọn khoảng ngày'
                          : '${DateFormat('dd/MM/yy').format(range!.start)} - ${DateFormat('dd/MM/yy').format(range!.end)}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final selected = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                        initialDateRange: range,
                      );
                      if (selected != null) {
                        setSheetState(() => range = selected);
                      }
                    },
                  ),
                  DropdownButtonFormField<bool?>(
                    initialValue: income,
                    decoration: const InputDecoration(
                      labelText: 'Loại giao dịch',
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Tất cả')),
                      DropdownMenuItem(value: false, child: Text('Chi tiêu')),
                      DropdownMenuItem(value: true, child: Text('Thu nhập')),
                    ],
                    onChanged: (v) => setSheetState(() => income = v),
                  ),
                  DropdownButtonFormField<String?>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Danh mục'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Tất cả danh mục'),
                      ),
                      ...categories.map(
                        (v) => DropdownMenuItem(value: v, child: Text(v)),
                      ),
                    ],
                    onChanged: (v) => setSheetState(() => category = v),
                  ),
                  DropdownButtonFormField<String?>(
                    initialValue: account,
                    decoration: const InputDecoration(labelText: 'Tài khoản'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Tất cả tài khoản'),
                      ),
                      ...accounts.map(
                        (v) => DropdownMenuItem(value: v, child: Text(v)),
                      ),
                    ],
                    onChanged: (v) => setSheetState(() => account = v),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: minController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Từ số tiền',
                            suffixText: currencyInfo(
                              CurrencyService.primaryCurrency,
                            ).symbol,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: maxController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Đến số tiền',
                            suffixText: currencyInfo(
                              CurrencyService.primaryCurrency,
                            ).symbol,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            range = null;
                            category = null;
                            account = null;
                            income = null;
                            minController.clear();
                            maxController.clear();
                          });
                        },
                        child: const Text('Xóa lọc'),
                      ),
                      const Spacer(),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD740),
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () {
                          setState(() {
                            _range = range;
                            _category = category;
                            _account = account;
                            _isIncome = income;
                            _minAmount = double.tryParse(minController.text);
                            _maxAmount = double.tryParse(maxController.text);
                          });
                          Navigator.pop(sheetContext);
                        },
                        child: const Text('Áp dụng'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    minController.dispose();
    maxController.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7F7F7),
    appBar: AppBar(
      backgroundColor: const Color(0xFFFFD740),
      title: const Text(
        'Tìm kiếm',
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
      iconTheme: const IconThemeData(color: Colors.black),
      actions: [
        IconButton(
          tooltip: 'Xuất Excel',
          onPressed: _exporting
              ? null
              : () async {
                  setState(() => _exporting = true);
                  try {
                    await ExcelService.exportAndShare(
                      _results(HiveService.getBox().values.toList()),
                    );
                  } catch (e, stackTrace) {
                    ErrorLogger.log('SearchScreen.exportExcel', e, stackTrace);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Không thể xuất tệp Excel. Vui lòng thử lại.',
                        ),
                      ),
                    );
                  } finally {
                    if (mounted) setState(() => _exporting = false);
                  }
                },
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
        final all = box.values.toList().cast<Expense>();
        final results = _results(all);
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
                      decoration: InputDecoration(
                        hintText: 'Tên giao dịch, ghi chú, danh mục',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Bộ lọc',
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD740),
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () => _showFilters(all),
                    icon: const Icon(Icons.tune),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${results.length} giao dịch',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: Text('Không tìm thấy giao dịch phù hợp'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: results.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1, indent: 72),
                      itemBuilder: (context, i) {
                        final e = results[i];
                        final isTransfer = e.isTransfer;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(
                              0xFFFFD740,
                            ).withValues(alpha: .25),
                            child: Icon(
                              isTransfer
                                  ? Icons.swap_horiz
                                  : e.isIncome
                                  ? Icons.south_west
                                  : Icons.north_east,
                              color: Colors.black87,
                            ),
                          ),
                          title: Text(
                            isTransfer
                                ? '${e.accountName} → ${e.transferToAccountName}'
                                : e.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${isTransfer ? 'Chuyển khoản · Nhận ${CurrencyService.format(e.transferToAmount, currencyCode: e.transferToCurrencyCode)}' : e.category} · ${DateFormat('dd/MM/yyyy').format(e.date)}${e.note.isEmpty ? '' : '\n${e.note}'}',
                          ),
                          isThreeLine: e.note.isNotEmpty,
                          trailing: Text(
                            isTransfer
                                ? CurrencyService.format(
                                    e.amount,
                                    currencyCode: e.accountCurrencyCode,
                                  )
                                : '${e.isIncome ? '+' : '-'}${CurrencyService.format(e.amount, currencyCode: e.accountCurrencyCode)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isTransfer
                                  ? Colors.blueGrey
                                  : e.isIncome
                                  ? Colors.green[700]
                                  : Colors.black87,
                            ),
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddExpenseScreen(expense: e),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );

  List<Expense> _results(List<Expense> all) {
    final query = _query.text.trim().toLowerCase();
    return all.where((e) {
      final textMatch =
          query.isEmpty ||
          [
            e.title,
            e.note,
            e.category,
          ].any((s) => s.toLowerCase().contains(query));
      final dateMatch =
          _range == null ||
          (!e.date.isBefore(
                DateTime(
                  _range!.start.year,
                  _range!.start.month,
                  _range!.start.day,
                ),
              ) &&
              !e.date.isAfter(
                DateTime(
                  _range!.end.year,
                  _range!.end.month,
                  _range!.end.day,
                  23,
                  59,
                  59,
                ),
              ));
      return textMatch &&
          dateMatch &&
          (_category == null || e.category == _category) &&
          (_account == null ||
              e.accountName == _account ||
              e.transferToAccountName == _account) &&
          (_isIncome == null || (!e.isTransfer && e.isIncome == _isIncome)) &&
          (_minAmount == null || e.amount >= _minAmount!) &&
          (_maxAmount == null || e.amount <= _maxAmount!);
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}
