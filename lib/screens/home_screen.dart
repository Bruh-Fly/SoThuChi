import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:money_checker/screens/chart_screen.dart';
import 'package:money_checker/screens/report_screen.dart';
import '../models/expense.dart';
import '../services/hive_service.dart';
import '../services/account_transaction_service.dart';
import 'add_expense_screen.dart';
import 'search_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  // HÀM MAP ICON ĐỘNG DỰA TRÊN TÊN DANH MỤC ĐÃ LƯU
  IconData _getCategoryIcon(String title) {
    switch (title) {
      case "Mua sắm":
        return Icons.shopping_cart;
      case "Đồ ăn":
        return Icons.restaurant;
      case "Điện thoại":
        return Icons.phone_android;
      case "Giải trí":
        return Icons.videogame_asset;
      case "Giáo dục":
        return Icons.school;
      case "Sắc đẹp":
        return Icons.content_cut;
      case "Thể thao":
        return Icons.directions_run;
      case "Xã hội":
        return Icons.groups;
      case "Đi lại":
        return Icons.directions_bus;
      case "Quần áo":
        return Icons.checkroom;
      case "Ô tô":
        return Icons.directions_car;
      case "Rượu":
        return Icons.local_bar;
      case "Thuốc lá":
        return Icons.smoking_rooms;
      case "Thiết bị điện tử":
        return Icons.computer;
      case "Du lịch":
        return Icons.flight;
      case "Sức khỏe":
        return Icons.favorite;
      case "Lương":
        return Icons.attach_money;
      case "Thưởng":
        return Icons.card_giftcard;
      case "Đầu tư":
        return Icons.show_chart;
      case "Bán hàng":
        return Icons.store;
      case "Tiền phụ cấp":
        return Icons.account_balance_wallet;
      case "Tiền lãi":
        return Icons.savings;
      case "Quà tặng":
        return Icons.redeem;
      case "Khoản đầu tư":
        return Icons.trending_up;
      default:
        return Icons.monetization_on;
    }
  }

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

  // Hàm hiển thị menu
  void _showLedgerMenu(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "LedgerMenu",
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.topCenter,
          child: Container(
            margin: EdgeInsets.only(
              top: kToolbarHeight + MediaQuery.of(context).padding.top,
            ),
            color: Colors.white,
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.menu_book, color: Colors.black87),
                    title: const Text(
                      "Mặc định",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      "Sổ quỹ cá nhân",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    trailing: const Icon(Icons.check, color: Colors.black87),
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.menu_book, color: Colors.black87),
                    title: const Text(
                      "Sổ quỹ của đội",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      "Chia sẻ với nhiều người",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildVipBadge(),
                        const SizedBox(width: 8),
                        const Icon(Icons.lock, color: Colors.black87, size: 20),
                      ],
                    ),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.menu_book, color: Colors.black87),
                    title: const Text(
                      "Sổ quỹ kinh doanh",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      "Thích hợp cho mục đích kinh doanh",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildVipBadge(),
                        const SizedBox(width: 8),
                        const Icon(Icons.lock, color: Colors.black87, size: 20),
                      ],
                    ),
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFF5F5F5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "Thêm",
                                  style: TextStyle(color: Colors.black87),
                                ),
                                const SizedBox(width: 6),
                                _buildVipBadge(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFF5F5F5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text(
                              "Tham gia",
                              style: TextStyle(color: Colors.black87),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    );
  }

  Widget _buildVipBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD740).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        "VIP",
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
          color: Colors.black87,
        ),
      ),
    );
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
    final currencyFormat = NumberFormat("#,###");

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD740),
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            _showLedgerMenu(context);
          },
          icon: const Icon(Icons.menu, color: Colors.black),
        ),
        title: const Text(
          "Sổ thu chi",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
            icon: const Icon(Icons.search, color: Colors.black),
          ),
          IconButton(
            onPressed: () => _selectDate(context),
            icon: const Icon(Icons.calendar_month, color: Colors.black),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: HiveService.getBox().listenable(),
        builder: (context, Box<Expense> box, _) {
          final allExpensesList = box.values.toList().cast<Expense>();

          // LỌC: Chỉ lấy data thuộc tháng và năm đang chọn
          final expenses = allExpensesList.where((item) {
            return item.date.month == selectedMonth &&
                item.date.year == selectedYear;
          }).toList();

          // TÍNH TOÁN TỔNG SỐ TIỀN
          double totalIncome = 0;
          double totalExpense = 0;
          for (var item in expenses) {
            if (item.isTransfer) continue;
            if (item.isIncome) {
              totalIncome += item.amount;
            } else {
              totalExpense += item.amount;
            }
          }
          double balance = totalIncome - totalExpense;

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
                      currencyFormat.format(totalExpense),
                    ),
                    _buildSummaryColumn(
                      "Thu nhập",
                      currencyFormat.format(totalIncome),
                    ),
                    _buildSummaryColumn(
                      "Số dư",
                      currencyFormat.format(balance),
                    ),
                  ],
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
                          final originalIndex = allExpensesList.indexOf(item);

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isTransfer
                                  ? Colors.blueGrey[100]
                                  : isIncome
                                  ? Colors.pink[100]
                                  : Colors.orange[100],
                              child: Icon(
                                isTransfer
                                    ? Icons.swap_horiz
                                    : _getCategoryIcon(item.title),
                                color: isTransfer
                                    ? Colors.blueGrey
                                    : isIncome
                                    ? Colors.pink
                                    : Colors.orange,
                              ),
                            ),
                            title: Text(
                              isTransfer
                                  ? '${item.accountName} → ${item.transferToAccountName}'
                                  : item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              '${DateFormat('dd/MM/yyyy').format(item.date)}${isTransfer ? ' · Nhận ${currencyFormat.format(item.transferToAmount)} ${item.transferToCurrencyCode}' : ''}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isTransfer
                                      ? '${currencyFormat.format(item.amount)} ${item.accountCurrencyCode}'
                                      : "${isIncome ? "" : "-"}${currencyFormat.format(item.amount)}đ",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddExpenseScreen(
                                          expense: item,
                                          index: originalIndex,
                                        ),
                                      ),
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
                                      } catch (error) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Không thể xóa giao dịch: $error',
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
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 5,
        clipBehavior: Clip.antiAlias,
        child: Container(
          height: 60,
          color: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(Icons.description, "Trang chủ", true, () {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const HomeScreen(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  ),
                );
              }),
              _buildBottomNavItem(
                Icons.pie_chart_outline,
                "Biểu đồ",
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const ChartScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
              ),
              const SizedBox(width: 40),
              _buildBottomNavItem(Icons.assignment, "Báo cáo", false, () {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const ReportScreen(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  ),
                );
              }),
              _buildBottomNavItem(
                Icons.person_outline,
                "Tôi",
                false,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const AddExpenseScreen(),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            ),
          );
        },
        backgroundColor: const Color(0xFFFFD740),
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add, size: 32, color: Colors.black87),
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

  Widget _buildBottomNavItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isActive ? const Color(0xFFFFD740) : Colors.grey,
            size: 24,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isActive ? const Color(0xFFFFD740) : Colors.grey,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
