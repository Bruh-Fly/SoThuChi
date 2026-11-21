import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../app_routes.dart';
import '../models/expense.dart';
import '../services/category_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../services/account_transaction_service.dart';
import '../services/transaction_summary_service.dart';
import '../utils/error_logger.dart';
import '../widgets/category/category_icon.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  // Hàm chọn ngày từ lịch
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFFD740),
              onPrimary: Colors.black,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedMonth = picked.month;
        selectedYear = picked.year;
      });
    }
  }

  void _showYearpicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Chọn năm"),
          content: SizedBox(
            width: 300,
            height: 300,
            child: YearPicker(
              firstDate: DateTime(2000),
              lastDate: DateTime(2101),
              selectedDate: DateTime(selectedYear, 1, 1),
              onChanged: (DateTime datetime) {
                setState(() {
                  selectedYear = datetime.year;
                });
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
  }

  void _showMonthPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: 250,
          child: Column(
            children: [
              const Text(
                "Chọn tháng",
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
                  itemBuilder: (context, index) {
                    int month = index + 1;
                    bool isSelected = month == selectedMonth;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedMonth = month;
                        });
                        Navigator.pop(context);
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
                          "Thg $month",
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD740),
        elevation: 0,
        title: const Text(
          "Sổ thu chi",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
            icon: const Icon(Icons.search, color: Colors.black),
          ),
          IconButton(
            onPressed: () => _selectDate(context),
            icon: const Icon(Icons.calendar_month, color: Colors.black),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: CurrencyService.listenable,
        builder: (context, _, _) => ValueListenableBuilder(
          valueListenable: CategoryService.listenable,
          builder: (context, _, _) => ValueListenableBuilder(
            valueListenable: HiveService.getBox().listenable(),
            builder: (context, Box<Expense> box, _) {
          final summary = TransactionSummaryService.summarizeMonth(
            box.values,
            selectedMonth,
            selectedYear,
          );
          final expenses = summary.items;
          final totalIncome = summary.totalIncome;
          final totalExpense = summary.totalExpense;
          final balance = summary.balance;

          return Column(
            children: [
              // --- 1. PHẦN HEADER MÀU VÀNG CHUẨN ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                color: const Color(0xFFFFD740),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => _showMonthPicker(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => _showYearpicker(context),
                            child: Text(
                              "$selectedYear",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                "Thg $selectedMonth",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down, size: 20),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _buildSummaryColumn(
                      "Chi tiêu",
                      CurrencyService.format(
                        totalExpense,
                        currencyCode: summary.currencyCode,
                      ),
                    ),
                    _buildSummaryColumn(
                      "Thu nhập",
                      CurrencyService.format(
                        totalIncome,
                        currencyCode: summary.currencyCode,
                      ),
                    ),
                    _buildSummaryColumn(
                      "Số dư",
                      CurrencyService.format(
                        balance,
                        currencyCode: summary.currencyCode,
                      ),
                    ),
                  ],
                ),
              ),
              if (summary.hasForeignCurrency)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFFF8E1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Text(
                    'Tổng đang quy đổi tham khảo sang ${summary.currencyCode} theo tỷ giá trong Cài đặt.',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),

              // --- 2. DANH SÁCH CHI TIÊU ---
              Expanded(
                child: expenses.isEmpty
                    ? const Center(
                        child: Text("Chưa có chi tiêu nào trong tháng này"),
                      )
                    : ListView.builder(
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final item = expenses[index];
                          final isIncome = item.isIncome;
                          final isTransfer = item.isTransfer;
                          final matchedCategory = isTransfer
                              ? null
                              : CategoryService.find(
                                  id: item.categoryId,
                                  name: item.category.isNotEmpty
                                      ? item.category
                                      : item.title,
                                  isIncome: isIncome,
                                );

                          return ListTile(
                            leading: isTransfer
                                ? CircleAvatar(
                                    backgroundColor: Colors.blueGrey[100],
                                    child: const Icon(
                                      Icons.swap_horiz,
                                      color: Colors.blueGrey,
                                    ),
                                  )
                                : matchedCategory != null
                                ? CategoryIcon(
                                    iconId: matchedCategory.iconId,
                                    colorHex: matchedCategory.colorHex,
                                    size: 40,
                                    iconSize: 22,
                                  )
                                : CircleAvatar(
                                    backgroundColor: isIncome
                                        ? Colors.pink[100]
                                        : Colors.orange[100],
                                    child: Icon(
                                      Icons.monetization_on,
                                      color: isIncome
                                          ? Colors.pink
                                          : Colors.orange,
                                    ),
                                  ),
                            title: Text(
                              isTransfer
                                  ? '${item.accountName} → ${item.transferToAccountName}'
                                  : (matchedCategory?.name ?? item.title),
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              '${DateFormat('dd/MM/yyyy').format(item.date)}${isTransfer ? ' · Nhận ${CurrencyService.format(item.transferToAmount, currencyCode: item.transferToCurrencyCode)}' : ''}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isTransfer
                                      ? CurrencyService.format(
                                          item.amount,
                                          currencyCode:
                                              item.accountCurrencyCode,
                                        )
                                      : '${isIncome ? '' : '-'}${CurrencyService.format(item.amount, currencyCode: item.accountCurrencyCode)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.addExpense,
                                      arguments: AddExpenseArgs(expense: item),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                    size: 20,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text("Xác nhận xóa"),
                                        content: const Text(
                                          "Bạn có muốn xóa giao dịch này?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: const Text("Hủy"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: const Text(
                                              "Xóa",
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      try {
                                        await AccountTransactionService.delete(
                                          item,
                                        );
                                      } catch (error, stackTrace) {
                                        ErrorLogger.log(
                                          'HomeScreen.deleteExpense',
                                          error,
                                          stackTrace,
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Không thể xóa giao dịch. Vui lòng thử lại.',
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      ),
      ),
    );
  }

  Widget _buildSummaryColumn(String title, String amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 6),
        Text(
          amount,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
