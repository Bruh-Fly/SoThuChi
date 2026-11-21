import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/expense.dart';
import '../../services/currency_service.dart';
import '../../services/transaction_search_service.dart';
import '../../utils/currency_data.dart';
import '../../utils/number_input_helper.dart';

/// Bottom sheet bộ lọc giao dịch cho màn Tìm kiếm.
Future<SearchFilterCriteria?> showSearchFilterSheet(
  BuildContext context, {
  required List<Expense> allExpenses,
  required SearchFilterCriteria initial,
}) async {
  final categories =
      allExpenses
          .map((e) => e.category)
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
  final accounts =
      allExpenses
          .map((e) => e.accountName)
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
  final minController = TextEditingController(
    text: initial.minAmount != null
        ? formatEditableAmount(initial.minAmount!)
        : '',
  );
  final maxController = TextEditingController(
    text: initial.maxAmount != null
        ? formatEditableAmount(initial.maxAmount!)
        : '',
  );
  var range = initial.range;
  var category = initial.category;
  var account = initial.account;
  var income = initial.isIncome;

  final result = await showModalBottomSheet<SearchFilterCriteria>(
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
                        Navigator.pop(
                          sheetContext,
                          SearchFilterCriteria(
                            query: initial.query,
                            range: range,
                            category: category,
                            account: account,
                            isIncome: income,
                            minAmount: parseEditableAmount(minController.text),
                            maxAmount: parseEditableAmount(maxController.text),
                          ),
                        );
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
  return result;
}
