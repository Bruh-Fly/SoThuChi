import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../services/hive_service.dart';
import '../utils/category_icons.dart';
import 'chart_screen.dart';
import 'home_screen.dart';
import 'report_screen.dart';
import 'profile_screen.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;
  final int? index;

  const AddExpenseScreen({super.key, this.expense, this.index});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  bool isIncome = false;
  String selectedCategory = "";
  String amountStr = "0"; 
  String note = "";
  String selectedAccount = 'Tiền mặt';
  DateTime selectedDate = DateTime.now();
  
  final PageController _pageController = PageController();
  late final TextEditingController _noteController;
  bool _showKeypad = false;

  final expenseCategories = [
    {"name": "Mua sắm", "icon": Icons.shopping_cart},
    {"name": "Đồ ăn", "icon": Icons.restaurant},
    {"name": "Điện thoại", "icon": Icons.phone_android},
    {"name": "Giải trí", "icon": Icons.videogame_asset},
    {"name": "Giáo dục", "icon": Icons.school},
    {"name": "Sắc đẹp", "icon": Icons.content_cut},
    {"name": "Thể thao", "icon": Icons.directions_run},
    {"name": "Xã hội", "icon": Icons.groups},
    {"name": "Đi lại", "icon": Icons.directions_bus},
    {"name": "Quần áo", "icon": Icons.checkroom},
    {"name": "Ô tô", "icon": Icons.directions_car},
    {"name": "Rượu", "icon": Icons.local_bar},
    {"name": "Thuốc lá", "icon": Icons.smoking_rooms},
    {"name": "Thiết bị điện tử", "icon": Icons.computer},
    {"name": "Du lịch", "icon": Icons.flight},
    {"name": "Sức khỏe", "icon": Icons.favorite},
  ];

  final incomeCategories = [
    {"name": "Lương", "icon": Icons.attach_money},
    {"name": "Thưởng", "icon": Icons.card_giftcard},
    {"name": "Đầu tư", "icon": Icons.show_chart},
    {"name": "Bán hàng", "icon": Icons.store},
    {"name": "Tiền phụ cấp", "icon": Icons.account_balance_wallet},
    {"name": "Tiền lãi", "icon": Icons.savings},
    {"name": "Quà tặng", "icon": Icons.redeem},
    {"name": "Khác", "icon": Icons.more_horiz},
  ];

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.expense?.note ?? '');
    final savedCategories = HiveService.settings.get('categories');
    if (savedCategories is List) {
      for (final value in savedCategories) {
        final category = Map<String, dynamic>.from(value as Map);
        final name = category['name'] as String;
        final icon = categoryIconFromCodePoint(category['icon'] as int);
        if (!expenseCategories.any((entry) => entry['name'] == name)) expenseCategories.add({'name': name, 'icon': icon});
        if (!incomeCategories.any((entry) => entry['name'] == name)) incomeCategories.add({'name': name, 'icon': icon});
      }
    }
    if (widget.expense != null) {
      isIncome = widget.expense!.isIncome;
      selectedCategory = widget.expense!.title;
      amountStr = widget.expense!.amount.toInt().toString();
      selectedDate = widget.expense!.date;
      note = widget.expense!.note;
      selectedAccount = widget.expense!.accountName.isEmpty ? 'Tiền mặt' : widget.expense!.accountName;
      _showKeypad = true;
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isIncome) _pageController.jumpToPage(1);
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _onKeypadPressed(String text) {
    setState(() {
      if (text == "⌫") {
        if (amountStr.length > 1) {
          amountStr = amountStr.substring(0, amountStr.length - 1);
        } else {
          amountStr = "0";
        }
      } else if (text == "Hôm nay" || text.contains("/")) {
        _pickDate();
      } else if (text == "000") {
        if (amountStr != "0" && amountStr.length < 9) amountStr += "000";
      } else if (text == "+" || text == "-") {
      } else {
        if (amountStr == "0") {
          amountStr = text;
        } else if (amountStr.length < 10) {
          amountStr += text;
        }
      }
    });
  }

  void _save() {
    final amount = double.tryParse(amountStr) ?? 0;
    if (amount <= 0 || selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng chọn danh mục và nhập số tiền lớn hơn 0!")),
      );
      return;
    }

    final box = HiveService.getBox();

    if (widget.index != null) {
      widget.expense!.title = selectedCategory;
      widget.expense!.amount = amount;
      widget.expense!.category = selectedCategory;
      widget.expense!.isIncome = isIncome;
      widget.expense!.date = selectedDate;
      widget.expense!.note = note.trim();
      widget.expense!.accountName = selectedAccount;
      widget.expense!.save();
    } else {
      final newExpense = Expense(
        title: selectedCategory,
        amount: amount,
        category: selectedCategory,
        date: selectedDate,
        isIncome: isIncome,
        note: note.trim(),
        accountName: selectedAccount,
      );
      box.add(newExpense);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat("#,###");
    double parsedAmount = double.tryParse(amountStr) ?? 0;
    final isToday = selectedDate.day == DateTime.now().day &&
        selectedDate.month == DateTime.now().month &&
        selectedDate.year == DateTime.now().year;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD740),
        elevation: 0,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Hủy", style: TextStyle(color: Colors.black, fontSize: 16)),
        ),
        title: Text(widget.expense != null ? "Sửa" : "Thêm", 
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFFFFD740),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black87),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _buildTabButton("Chi tiêu", !isIncome, 0),
                  _buildTabButton("Thu nhập", isIncome, 1),
                  _buildTabButton("Chuyển khoản", false, 2),
                ],
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                FocusScope.of(context).unfocus();
                setState(() {
                  _showKeypad = false;
                  selectedCategory = "";
                  amountStr = "0";
                  
                  if (index == 0) isIncome = false;
                  if (index == 1) isIncome = true;
                });
              },
              children: [
                _buildCategoryGrid(expenseCategories),
                _buildCategoryGrid(incomeCategories),
                const Center(child: Text("Chức năng chuyển khoản đang phát triển")),
              ],
            ),
          ),
          Container(
            color: Colors.grey[200],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                DropdownButton<String>(value: selectedAccount, underline: const SizedBox.shrink(), items: const ['Tiền mặt', 'Ngân hàng', 'Ví điện tử', 'Thẻ tín dụng'].map((name) => DropdownMenuItem(value: name, child: Text(name))).toList(), onChanged: (value) { if (value != null) setState(() => selectedAccount = value); }),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(Icons.assignment_ind_outlined, color: Colors.grey),
                    Text(
                      "${formatCurrency.format(parsedAmount)} đ",
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ],
                ),
                const Divider(color: Colors.grey),
                TextField(
                  controller: _noteController,
                  onChanged: (val) => note = val,
                  onTap: () {
                    setState(() {
                      _showKeypad = false;
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: "Ghi chú: Nhập ghi chú...",
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    isDense: true,
                    suffixIcon: Icon(Icons.camera_alt_outlined, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          if (_showKeypad)
            Container(
              color: Colors.grey[300],
              child: Table(
                children: [
                  TableRow(children: [
                    _buildNumKey("7"), 
                    _buildNumKey("8"), 
                    _buildNumKey("9"), 
                    _buildNumKey(isToday ? "Hôm nay" : "${selectedDate.day}/${selectedDate.month}", isAction: true),
                  ]),
                  TableRow(children: [
                    _buildNumKey("4"), 
                    _buildNumKey("5"), 
                    _buildNumKey("6"), 
                    _buildNumKey("+", isAction: true),
                  ]),
                  TableRow(children: [
                    _buildNumKey("1"), 
                    _buildNumKey("2"), 
                    _buildNumKey("3"), 
                    _buildNumKey("-", isAction: true),
                  ]),
                  TableRow(children: [
                    _buildNumKey("0"), 
                    _buildNumKey("000"), 
                    _buildNumKey("⌫"), 
                    _buildDoneKey(),
                  ]),
                ],
              ),
            ),
        ],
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
                    pageBuilder: (context, animation, secondaryAnimation) => const HomeScreen(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  ),
                );
              }),
              _buildBottomNavItem(Icons.pie_chart_outline, "Biểu đồ", false, () {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => const ChartScreen(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  ),
                );
              }),
              const SizedBox(width: 40), 
              _buildBottomNavItem(Icons.assignment, "Báo cáo", false, () {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => const ReportScreen(),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  ),
                );
              }),
              _buildBottomNavItem(Icons.person_outline, "Tôi", false, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFFFFD740),
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.add, size: 32, color: Colors.black87),
      ),
    );
  }

  Widget _buildTabButton(String title, bool isActive, int pageIndex) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          _pageController.animateToPage(
            pageIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? Colors.black : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: isActive ? const Color(0xFFFFD740) : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(categoryList) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.9,
      ),
      itemCount: categoryList.length,
      itemBuilder: (context, index) {
        final cat = categoryList[index];
        bool isSelected = selectedCategory == cat["name"];
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() {
              selectedCategory = cat["name"];
              _showKeypad = true;
            });
          },
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFFD740) : Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(cat["icon"], size: 28, color: Colors.black87),
              ),
              const SizedBox(height: 4),
              Text(
                cat["name"],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.black87),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNumKey(String text, {bool isAction = false}) {
    return TableCell(
      child: InkWell(
        onTap: () => _onKeypadPressed(text),
        child: Container(
          height: 50,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontSize: isAction ? 14 : 20,
              fontWeight: FontWeight.w500,
              color: (text == "Hôm nay" || text.contains("/")) ? Colors.orange[700] : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoneKey() {
    return TableCell(
      child: InkWell(
        onTap: _save,
        child: Container(
          height: 50,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: const Color(0xFFFFD740),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.check, color: Colors.black, size: 28),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isActive ? const Color(0xFFFFD740) : Colors.grey, size: 24),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: isActive ? const Color(0xFFFFD740) : Colors.grey, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
