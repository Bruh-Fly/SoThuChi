import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../data/accounts/account_icon_catalog.dart';
import '../models/expense.dart';
import '../models/category_model.dart';
import '../models/account.dart';
import '../services/account_transaction_service.dart';
import '../services/category_service.dart';
import '../services/hive_service.dart';
import '../widgets/account/account_picker_sheet.dart';
import '../widgets/account/account_selection_card.dart';
import '../widgets/category/category_grid.dart';
import 'chart_screen.dart';
import 'category_settings_screen.dart';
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
  String selectedCategoryId = "";
  String amountStr = "0";
  String note = "";
  String? selectedAccountId;
  String? sourceAccountId;
  String? targetAccountId;
  bool isTransfer = false;
  bool _saving = false;
  DateTime selectedDate = DateTime.now();

  final PageController _pageController = PageController();
  late final TextEditingController _noteController;
  bool _showKeypad = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.expense?.note ?? '');
    if (widget.expense != null) {
      isIncome = widget.expense!.isIncome;
      isTransfer = widget.expense!.isTransfer;
      selectedCategory = widget.expense!.title;
      selectedCategoryId = widget.expense!.categoryId;
      if (selectedCategoryId.isEmpty) {
        for (final category in CategoryService.ofType(isIncome)) {
          if (category.name == widget.expense!.category) {
            selectedCategoryId = category.id;
            break;
          }
        }
      }
      amountStr = widget.expense!.amount.toInt().toString();
      selectedDate = widget.expense!.date;
      note = widget.expense!.note;
      selectedAccountId = widget.expense!.accountId.isEmpty
          ? null
          : widget.expense!.accountId;
      sourceAccountId = widget.expense!.isTransfer
          ? widget.expense!.accountId
          : null;
      targetAccountId = widget.expense!.isTransfer
          ? widget.expense!.transferToAccountId
          : null;
      _showKeypad = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isTransfer) {
          _pageController.jumpToPage(2);
        } else if (isIncome) {
          _pageController.jumpToPage(1);
        }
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

  Future<void> _pickTransactionAccount() async {
    final account = await showAccountPickerSheet(
      context,
      selectedAccountId: selectedAccountId,
    );
    if (account != null && mounted) {
      setState(() => selectedAccountId = account.id);
    }
  }

  Future<void> _pickTransferSource() async {
    final account = await showAccountPickerSheet(
      context,
      selectedAccountId: sourceAccountId,
      excludeAccountId: targetAccountId,
    );
    if (account != null && mounted) {
      setState(() {
        sourceAccountId = account.id;
        _showKeypad = sourceAccountId != null && targetAccountId != null;
      });
    }
  }

  Future<void> _pickTransferTarget() async {
    final account = await showAccountPickerSheet(
      context,
      selectedAccountId: targetAccountId,
      excludeAccountId: sourceAccountId,
    );
    if (account != null && mounted) {
      setState(() {
        targetAccountId = account.id;
        _showKeypad = sourceAccountId != null && targetAccountId != null;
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

  Future<void> _save() async {
    if (_saving) return;
    final amount = double.tryParse(amountStr) ?? 0;
    if (amount <= 0 || (!isTransfer && selectedCategory.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng chọn danh mục và nhập số tiền lớn hơn 0!"),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final existing = widget.expense;
      if (isTransfer) {
        if (sourceAccountId == null || targetAccountId == null) {
          throw const InsufficientTransferBalanceException(
            'Hãy chọn tài khoản nguồn và tài khoản đích.',
          );
        }
        await AccountTransactionService.transfer(
          sourceAccountId: sourceAccountId!,
          targetAccountId: targetAccountId!,
          amount: amount,
          date: selectedDate,
          note: note,
          existing: existing,
        );
      } else {
        final value = Expense(
          title: selectedCategory,
          amount: amount,
          category: selectedCategory,
          date: selectedDate,
          isIncome: isIncome,
          categoryId: selectedCategoryId,
          note: note.trim(),
          accountId: selectedAccountId ?? '',
        );
        final overdrawn = await AccountTransactionService.save(
          value,
          existing: existing,
        );
        if (overdrawn && mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Chi tiêu đã vượt quá số dư tài khoản'),
                duration: Duration(seconds: 2),
              ),
            );
        }
      }
      if (mounted) Navigator.pop(context);
    } on InsufficientTransferBalanceException catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể lưu giao dịch: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat("#,###");
    double parsedAmount = double.tryParse(amountStr) ?? 0;
    final isToday =
        selectedDate.day == DateTime.now().day &&
        selectedDate.month == DateTime.now().month &&
        selectedDate.year == DateTime.now().year;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD740),
        elevation: 0,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "Hủy",
            style: TextStyle(color: Colors.black, fontSize: 16),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Lưu giao dịch',
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.checklist_rtl_outlined, size: 26),
          ),
        ],
        title: Text(
          widget.expense != null ? "Sửa" : "Thêm",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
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
                  _buildTabButton("Chuyển khoản", isTransfer, 2),
                  IconButton(
                    tooltip: 'Cài đặt danh mục',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CategorySettingsScreen(isIncome: isIncome),
                      ),
                    ),
                    icon: const Icon(Icons.settings_outlined),
                  ),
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
                  isTransfer = index == 2;

                  if (index == 0) isIncome = false;
                  if (index == 1) isIncome = true;
                });
              },
              children: [
                _buildCategoryList(false),
                _buildCategoryList(true),
                _buildTransferAccounts(),
              ],
            ),
          ),
          if (!isTransfer ||
              (sourceAccountId != null && targetAccountId != null))
            _buildEntryPanel(formatCurrency, parsedAmount),
          if (_showKeypad)
            Container(
              color: Colors.grey[300],
              child: Table(
                children: [
                  TableRow(
                    children: [
                      _buildNumKey("7"),
                      _buildNumKey("8"),
                      _buildNumKey("9"),
                      _buildNumKey(
                        isToday
                            ? "Hôm nay"
                            : "${selectedDate.day}/${selectedDate.month}",
                        isAction: true,
                      ),
                    ],
                  ),
                  TableRow(
                    children: [
                      _buildNumKey("4"),
                      _buildNumKey("5"),
                      _buildNumKey("6"),
                      _buildNumKey("+", isAction: true),
                    ],
                  ),
                  TableRow(
                    children: [
                      _buildNumKey("1"),
                      _buildNumKey("2"),
                      _buildNumKey("3"),
                      _buildNumKey("-", isAction: true),
                    ],
                  ),
                  TableRow(
                    children: [
                      _buildNumKey("0"),
                      _buildNumKey("000"),
                      _buildNumKey("⌫"),
                      _buildDoneKey(),
                    ],
                  ),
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

  Widget _buildCategoryList(bool income) {
    return ValueListenableBuilder(
      valueListenable: CategoryService.listenable,
      builder: (context, _, child) {
        final categories = CategoryService.ofType(income);
        final currentId = selectedCategoryId.isNotEmpty
            ? selectedCategoryId
            : _categoryIdForName(categories, selectedCategory);
        return CategoryGrid(
          categories: categories,
          selectedCategoryId: currentId,
          onCategorySelected: (category) {
            FocusScope.of(context).unfocus();
            setState(() {
              selectedCategory = category.name;
              selectedCategoryId = category.id;
              _showKeypad = true;
            });
          },
        );
      },
    );
  }

  Widget _buildTransferAccounts() => ValueListenableBuilder(
    valueListenable: HiveService.getAccountBox().listenable(),
    builder: (context, _, _) {
      final accounts = HiveService.getAccountBox().values;
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: AccountSelectionCard(
                  account: _accountById(accounts, sourceAccountId),
                  emptyLabel: 'Lựa chọn',
                  onTap: _pickTransferSource,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Icon(Icons.arrow_forward, size: 32),
              ),
              Expanded(
                child: AccountSelectionCard(
                  account: _accountById(accounts, targetAccountId),
                  emptyLabel: 'Lựa chọn',
                  onTap: _pickTransferTarget,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _buildEntryPanel(
    NumberFormat formatCurrency,
    double parsedAmount,
  ) => ValueListenableBuilder(
    valueListenable: HiveService.getAccountBox().listenable(),
    builder: (context, _, _) {
      final selected = isTransfer
          ? _accountById(HiveService.getAccountBox().values, sourceAccountId)
          : _accountById(HiveService.getAccountBox().values, selectedAccountId);
      return Container(
        color: Colors.grey[200],
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: isTransfer
                      ? 'Chọn tài khoản nguồn'
                      : 'Chọn tài khoản',
                  onPressed: isTransfer
                      ? _pickTransferSource
                      : _pickTransactionAccount,
                  icon: Icon(
                    selected == null
                        ? Icons.account_balance_wallet_outlined
                        : AccountIconCatalog.iconByCodePoint(selected.iconCode),
                    color: Colors.black54,
                  ),
                ),
                Expanded(
                  child: Text(
                    selected?.name ?? 'Không gắn tài khoản',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ),
                if (selected != null)
                  IconButton(
                    tooltip: 'Bỏ chọn tài khoản',
                    onPressed: () => setState(() {
                      if (isTransfer) {
                        sourceAccountId = null;
                        _showKeypad = false;
                      } else {
                        selectedAccountId = null;
                      }
                    }),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                Text(
                  '${formatCurrency.format(parsedAmount)} ${selected?.currencyCode ?? 'đ'}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.grey),
            TextField(
              controller: _noteController,
              onChanged: (value) => note = value,
              onTap: () => setState(() => _showKeypad = false),
              decoration: const InputDecoration(
                hintText: 'Ghi chú: Nhập ghi chú...',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                isDense: true,
                suffixIcon: Icon(Icons.camera_alt_outlined, color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    },
  );

  Account? _accountById(Iterable<Account> accounts, String? id) {
    if (id == null) return null;
    for (final account in accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  String? _categoryIdForName(List<CategoryModel> categories, String name) {
    for (final category in categories) {
      if (category.name == name) return category.id;
    }
    return null;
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
              color: (text == "Hôm nay" || text.contains("/"))
                  ? Colors.orange[700]
                  : Colors.black87,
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
