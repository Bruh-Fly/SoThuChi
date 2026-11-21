import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/accounts/account_icon_catalog.dart';
import '../models/expense.dart';
import '../models/category_model.dart';
import '../models/account.dart';
import '../services/account_transaction_service.dart';
import '../services/category_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../utils/currency_data.dart';
import '../utils/error_logger.dart';
import '../utils/number_input_helper.dart';
import '../widgets/account/account_picker_sheet.dart';
import '../widgets/account/account_selection_card.dart';
import '../widgets/category/category_grid.dart';
import 'category_settings_screen.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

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
      final matchedCategory = isTransfer
          ? null
          : CategoryService.find(
              id: widget.expense!.categoryId,
              name: widget.expense!.category.isNotEmpty
                  ? widget.expense!.category
                  : widget.expense!.title,
              isIncome: isIncome,
            );
      selectedCategory = matchedCategory?.name ?? widget.expense!.title;
      selectedCategoryId = matchedCategory?.id ?? widget.expense!.categoryId;
      amountStr = formatEditableAmount(widget.expense!.amount);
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

  String _activeCurrencyCode() {
    final accounts = HiveService.getAccountBox().values;
    final id = isTransfer ? sourceAccountId : selectedAccountId;
    final selected = _accountById(accounts, id);
    return CurrencyService.effectiveCode(selected?.currencyCode);
  }

  void _normalizeAmountForCurrency(String currencyCode) {
    final parsed = double.tryParse(amountStr) ?? 0;
    if (parsed == 0) {
      amountStr = '0';
      return;
    }
    amountStr = formatEditableAmount(CurrencyService.round(parsed, currencyCode));
  }

  Future<void> _pickTransactionAccount() async {
    final account = await showAccountPickerSheet(
      context,
      selectedAccountId: selectedAccountId,
    );
    if (account != null && mounted) {
      setState(() {
        selectedAccountId = account.id;
        _normalizeAmountForCurrency(account.currencyCode);
      });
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
        _normalizeAmountForCurrency(account.currencyCode);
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
    if (text == "Hôm nay" || text.contains("/")) {
      _pickDate();
      return;
    }
    final maxDecimals = currencyInfo(_activeCurrencyCode()).decimalDigits;
    setState(() {
      amountStr = applyKeypadInput(amountStr, text, maxDecimals: maxDecimals);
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
    } catch (error, stackTrace) {
      ErrorLogger.log('AddExpenseScreen.save', error, stackTrace);
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể lưu giao dịch. Vui lòng thử lại.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final parsedAmount = double.tryParse(amountStr) ?? 0;
    final activeCode = _activeCurrencyCode();
    final allowDecimal = currencyInfo(activeCode).decimalDigits > 0;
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
            _buildEntryPanel(parsedAmount),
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
                      _buildNumKey("C", isAction: true),
                    ],
                  ),
                  TableRow(
                    children: [
                      _buildNumKey("1"),
                      _buildNumKey("2"),
                      _buildNumKey("3"),
                      _buildNumKey("⌫"),
                    ],
                  ),
                  TableRow(
                    children: [
                      _buildNumKey("0"),
                      _buildNumKey("00"),
                      _buildNumKey(allowDecimal ? "." : "000"),
                      _buildDoneKey(),
                    ],
                  ),
                ],
              ),
            ),
        ],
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

  Widget _buildEntryPanel(double parsedAmount) => ValueListenableBuilder(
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
                  amountStr.endsWith('.')
                      ? '${CurrencyService.format(parsedAmount, currencyCode: selected?.currencyCode, showSymbol: false)}, ${currencyInfo(CurrencyService.effectiveCode(selected?.currencyCode)).symbol}'
                      : CurrencyService.format(
                          parsedAmount,
                          currencyCode: selected?.currencyCode,
                        ),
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
}
